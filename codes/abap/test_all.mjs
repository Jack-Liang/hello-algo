/**
 * File: test_all.mjs
 * Created Time: 2026-12-14
 * Author: Jack-Liang
 *
 * ABAP 代码必须部署到 SAP 系统后才能编译运行。本脚本借助开源工具在 Node.js 中做两层验证：
 *   1. abaplint 按 7.54 语法做静态检查；
 *   2. @abaplint/transpiler 将 ABAP 转译为 JavaScript，再由 @abaplint/runtime 运行。
 * 开源运行时并非 SAP 内核，只是开发期的辅助手段，代码最终仍需在 SAP 系统中激活验证。
 *
 * 用法：
 *   npm install
 *   npm test                                  静态检查并运行全部示例
 *   npm run test:diff                         额外与 Python 版逐文件比对输出（需要 python3）
 *   node test_all.mjs [--diff] [关键字 ...]    只运行路径中包含任一关键字的示例
 *
 * 文件头可用 " Compare: 标记声明与 Python 版的比对方式：
 *   none   输出不固定（如含随机数），只验证能运行、不参与比对；
 *   index  ABAP 的下标从 1 开始，比对前将输出中“索引 N”的数值减 1；
 *   unordered  遍历顺序取决于系统实现（如哈希表），比对前将空行分隔的各段内各行排序。
 */

import { spawnSync } from "node:child_process";
import {
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { dirname, join, relative } from "node:path";
import { fileURLToPath } from "node:url";
import { unzipSync } from "fflate";

// 开源 ABAP 类库：提供异常类等 SAP 标准类的替代实现
const OPEN_ABAP_CORE_ZIP = "https://codeload.github.com/open-abap/open-abap-core/zip/refs/heads/main";
const ANSI = { blue: "\x1b[34m", green: "\x1b[32m", yellow: "\x1b[33m", reset: "\x1b[0m" };

const root = dirname(fileURLToPath(import.meta.url));
const buildDir = join(root, ".build");
const srcDir = join(buildDir, "src");
const depsDir = join(buildDir, "deps", "open-abap-core");
const outputDir = join(buildDir, "output");
const pythonDir = join(root, "..", "python");
const python = process.platform === "win32" ? "python" : "python3";

const startTime = Date.now();
const args = process.argv.slice(2);
const withDiff = args.includes("--diff");
const filters = args.filter((arg) => !arg.startsWith("--"));

/** 执行命令并返回结果；给 stdio 时输出直接透传到终端 */
function run(cmd, cmdArgs, options = {}) {
  const result = spawnSync(cmd, cmdArgs, { cwd: root, encoding: "utf8", ...options });
  if (result.error) {
    throw result.error;
  }
  return result;
}

/** 通过 node 直接调用依赖包的入口脚本，避开 Windows 下 .bin 垫片无法直接执行的问题 */
function packageBin(name) {
  const manifest = JSON.parse(readFileSync(join(root, "node_modules", name, "package.json"), "utf8"));
  const script = typeof manifest.bin === "string" ? manifest.bin : Object.values(manifest.bin)[0];
  return join(root, "node_modules", name, script);
}

/** 递归收集目录下的全部 .abap 文件 */
function collect(dir) {
  const found = [];
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const full = join(dir, entry.name);
    if (entry.isDirectory()) {
      if (entry.name !== "node_modules" && entry.name !== ".build") {
        found.push(...collect(full));
      }
    } else if (entry.name.endsWith(".abap")) {
      found.push(full);
    }
  }
  return found;
}

/** 下载并解压 open-abap-core 到 depsDir */
async function downloadOpenAbapCore() {
  const response = await fetch(OPEN_ABAP_CORE_ZIP);
  if (!response.ok) {
    throw new Error(`下载 open-abap-core 失败：HTTP ${response.status}`);
  }
  const entries = unzipSync(new Uint8Array(await response.arrayBuffer()));
  // 压缩包内有一个顶层目录，写入时去掉
  const prefix = `${Object.keys(entries)[0].split("/")[0]}/`;
  for (const [entry, data] of Object.entries(entries)) {
    if (entry.endsWith("/")) {
      continue;
    }
    const target = join(depsDir, entry.slice(prefix.length));
    mkdirSync(dirname(target), { recursive: true });
    writeFileSync(target, data);
  }
}

/** 统一换行符，去掉行尾空白与末尾空行；连续空行合并为一行（列表起始处的空行数量与运行环境有关） */
function normalize(text) {
  return text.replace(/\r\n/g, "\n").replace(/[ \t]+$/gm, "").replace(/\n+$/, "").replace(/\n{2,}/g, "\n");
}

/** 按空行分段，各段内的行排序后拼接（用于遍历顺序不固定的示例） */
function sortBlocks(text) {
  return text
    .split("\n\n")
    .map((block) => block.split("\n").sort().join("\n"))
    .join("\n\n");
}

/** 读取文件头的 " Compare: 标记 */
function compareMode(file) {
  return readFileSync(join(root, file), "utf8").match(/^"\s*Compare:\s*(\w+)/im)?.[1].toLowerCase() ?? "exact";
}

/** 按行列出期望输出与实际输出的差异 */
function reportDiff(file, expected, actual) {
  const expectedLines = expected.split("\n");
  const actualLines = actual.split("\n");
  const rows = [];
  for (let i = 0; i < Math.max(expectedLines.length, actualLines.length); i += 1) {
    const want = expectedLines[i] ?? "<无此行>";
    const got = actualLines[i] ?? "<无此行>";
    if (want !== got) {
      rows.push(`  第 ${i + 1} 行  Python: ${JSON.stringify(want)}  ABAP: ${JSON.stringify(got)}`);
    }
  }
  return `${file}\n输出与 Python 版不一致：\n${rows.join("\n")}`;
}

// ---------- 1. 暂存源码 ----------
// utils 下的全局类按 abapGit 约定命名（如 zcl_x.clas.abap、zcl_x.clas.locals_imp.abap），原样暂存；
// 其余文件是报表程序，对象名取自 REPORT 语句
const programs = [];
rmSync(srcDir, { recursive: true, force: true });
rmSync(outputDir, { recursive: true, force: true });
mkdirSync(srcDir, { recursive: true });
for (const file of collect(root).sort()) {
  const rel = relative(root, file);
  const text = readFileSync(file, "utf8");
  const base = rel.slice(rel.lastIndexOf("/") + 1);
  if (base.split(".").length > 2) {
    writeFileSync(join(srcDir, base), text);
    continue;
  }
  const name = text.match(/^\s*REPORT\s+(\w+)/im)?.[1];
  if (!name) {
    console.error(`${rel}：未找到 REPORT 语句`);
    process.exit(1);
  }
  const object = name.toLowerCase();
  writeFileSync(join(srcDir, `${object}.prog.abap`), text);
  if (filters.length === 0 || filters.some((filter) => rel.includes(filter))) {
    programs.push({ object, file: rel });
  }
}
if (programs.length === 0) {
  console.log("没有匹配的示例文件");
  process.exit(0);
}

// ---------- 2. 准备开源 ABAP 类库 ----------
if (!existsSync(depsDir)) {
  console.log("首次运行，下载 open-abap-core");
  try {
    await downloadOpenAbapCore();
  } catch (error) {
    rmSync(depsDir, { recursive: true, force: true });
    throw error;
  }
}

// ---------- 3. 静态检查 ----------
console.log(`${ANSI.blue}静态检查（abaplint）${ANSI.reset}`);
const lint = run(process.execPath, [packageBin("@abaplint/cli"), "abaplint.json"], { stdio: "inherit" });
if (lint.status !== 0) {
  console.log(`${ANSI.yellow}静态检查未通过${ANSI.reset}`);
  process.exit(1);
}

// ---------- 4. 转译 ----------
console.log(`${ANSI.blue}转译（abap_transpile）${ANSI.reset}`);
const transpilerConfig = {
  input_folder: ".build/src",
  output_folder: ".build/output",
  libs: [{ url: "https://github.com/open-abap/open-abap-core", folder: ".build/deps/open-abap-core", files: "/src/**/*.*" }],
  write_unit_tests: false,
  write_source_map: false,
  options: { ignoreSyntaxCheck: false, addFilenames: false, addCommonJS: true, unknownTypes: "compileError" },
};
const transpilerConfigFile = join(buildDir, "transpiler.json");
writeFileSync(transpilerConfigFile, JSON.stringify(transpilerConfig, null, 2));
const transpile = run(process.execPath, [packageBin("@abaplint/transpiler-cli"), transpilerConfigFile], {
  stdio: "inherit",
});
if (transpile.status !== 0) {
  console.log(`${ANSI.yellow}转译未通过${ANSI.reset}`);
  process.exit(1);
}

// ---------- 5. 逐个运行 ----------
console.log(`${ANSI.blue}运行示例（共 ${programs.length} 个）${ANSI.reset}`);
const errors = [];
for (const { object, file } of programs) {
  const result = run(process.execPath, [join(outputDir, "project", `${object}.prog.mjs`)]);
  if (result.status !== 0) {
    errors.push(`${file}\n${result.stderr.trim()}`);
    console.log(`${ANSI.yellow}运行出错${ANSI.reset}  ${file}`);
    continue;
  }
  if (!withDiff) {
    // 未指定关键字时静默运行，只报告异常
    if (filters.length > 0) {
      console.log(`\n${file}`);
      process.stdout.write(result.stdout);
    }
    continue;
  }
  const mode = compareMode(file);
  if (mode === "none") {
    console.log(`${ANSI.green}仅运行${ANSI.reset}        ${file}`);
    continue;
  }
  const pythonFile = file.replace(/\.abap$/, ".py");
  if (!existsSync(join(pythonDir, pythonFile))) {
    console.log(`${ANSI.yellow}无 Python 对照${ANSI.reset}  ${file}`);
    continue;
  }
  const expected = run(python, [pythonFile], {
    cwd: pythonDir,
    env: { ...process.env, PYTHONIOENCODING: "utf-8" },
    timeout: 60_000,
  });
  if (expected.status !== 0) {
    errors.push(`${file}\nPython 版运行失败：\n${expected.stderr.trim()}`);
    continue;
  }
  // Python 版用 deque 表示队列，打印为 deque([...])，去掉包装再比较
  let expectedOutput = normalize(expected.stdout).replace(/deque\((\[[^\]]*\])\)/g, "$1");
  let actualOutput = normalize(result.stdout);
  // 对象的字符串表示含地址（Python）或类名（ABAP），统一为 <object>
  const objectRepr = /<[^<>\n]*\bobject\b[^<>\n]*>/g;
  expectedOutput = expectedOutput.replace(objectRepr, "<object>");
  actualOutput = actualOutput.replace(objectRepr, "<object>");
  if (mode === "index") {
    // “索引 3”“索引 = 3”“索引为 3”等各种写法
    actualOutput = actualOutput.replace(/索引(\s*(?:=|＝|为|是)?\s*)(\d+)/g, (_, sep, num) => `索引${sep}${Number(num) - 1}`);
  } else if (mode === "unordered") {
    expectedOutput = sortBlocks(expectedOutput);
    actualOutput = sortBlocks(actualOutput);
  }
  if (actualOutput !== expectedOutput) {
    errors.push(reportDiff(file, expectedOutput, actualOutput));
    console.log(`${ANSI.yellow}不一致${ANSI.reset}      ${file}`);
  } else {
    console.log(`${ANSI.green}一致${ANSI.reset}          ${file}`);
  }
}

// ---------- 6. 汇总 ----------
console.log(`\n${ANSI.blue}Tested ${programs.length} files${ANSI.reset}`);
if (errors.length > 0) {
  console.log(`${ANSI.yellow}Found problems in ${errors.length} files${ANSI.reset}`);
  console.error(`\n${errors.join("\n\n")}`);
  process.exit(1);
}
console.log(`${ANSI.green}PASS${ANSI.reset}`);
console.log(`Testing finishes after ${Date.now() - startTime} ms`);
