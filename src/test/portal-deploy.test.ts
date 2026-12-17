// @vitest-environment node
import { describe, expect, it } from "vitest";
import { mkdtempSync, mkdirSync, writeFileSync, readFileSync, realpathSync, symlinkSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

function runDeploy(failure = "") {
  const root = mkdtempSync(join(tmpdir(), "portal-deploy-test-"));
  const project = join(root, "portal");
  const bin = join(root, "bin");
  mkdirSync(bin);
  mkdirSync(join(project, ".releases", "old", ".output"), { recursive: true });
  symlinkSync(join(project, ".releases", "old"), join(project, ".current"));
  const settings = 'VITE_SUPABASE_URL=https://api.portalmitarbeiter.com\nVITE_SUPABASE_PUBLISHABLE_KEY=public-test-key\n';
  writeFileSync(join(project, ".env"), settings);
  writeFileSync(join(project, ".env.server"), settings);
  const mock = `#!/bin/bash
cmd="$(basename "$0")"
printf '%s %s\\n' "$cmd" "$*" >> "$TEST_LOG"
case "$cmd" in
  git)
    if [ "$1" = reset ]; then
      printf 'overwritten\\n' > "$PROJECT_DIR/.env"
      printf 'overwritten\\n' > "$PROJECT_DIR/.env.server"
      [ "$FAILURE" != git ] || exit 1
    fi
    ;;
  npm)
    if [ "$1" = run ]; then
      [ "$FAILURE" != build ] || exit 1
      mkdir -p "$PROJECT_DIR/.output/server" "$PROJECT_DIR/.output/public"
      touch "$PROJECT_DIR/.output/server/index.mjs"
    fi
    ;;
  systemctl)
    if [ "$1" = restart ] && [ "$FAILURE" = restart ] && [ ! -f "$RESTART_MARKER" ]; then
      touch "$RESTART_MARKER"; exit 1
    fi
    ;;
  curl) if [ "$FAILURE" = health ]; then printf 500; else printf 200; fi ;;
  crontab) printf 'lead-mailing-cron\\nauto-assign-cron\\n' ;;
esac
`;
  for (const name of ["git", "npm", "systemctl", "curl", "sleep", "journalctl", "crontab", "bun", "ssh", "psql"]) {
    writeFileSync(join(bin, name), mock, { mode: 0o755 });
  }
  const log = join(root, "commands.log");
  const result = spawnSync("bash", [resolve("scripts/deploy.sh")], {
    env: { ...process.env, PATH: `${bin}:${process.env["PATH"]}`, PROJECT_DIR: project,
      FAILURE: failure, TEST_LOG: log, RESTART_MARKER: join(root, "restart-failed"),
      REPO_URL: "https://example.org/test.git", PORT: "3000" },
    encoding: "utf8", timeout: 10000,
  });
  const output = {
    status: result.status, stdout: result.stdout,
    env: readFileSync(join(project, ".env"), "utf8"),
    serverEnv: readFileSync(join(project, ".env.server"), "utf8"),
    active: realpathSync(join(project, ".current")),
    old: join(project, ".releases", "old"),
    log: readFileSync(log, "utf8"), settings,
  };
  rmSync(root, { recursive: true, force: true });
  return output;
}

describe("Einfacher Portal-Deploy", () => {
  it("nutzt npm, erhält beide Einstellungen und aktiviert .current ohne fremde Server", () => {
    const result = runDeploy();
    expect(result.status).toBe(0);
    expect(result.stdout).toContain("NEUE VERSION AKTIV");
    expect(result.active).not.toBe(result.old);
    expect(result.env).toBe(result.settings);
    expect(result.serverEnv).toBe(result.settings);
    expect(result.log).toContain("npm install --no-package-lock --include=dev");
    expect(result.log).toContain("npm run build");
    expect(result.log).not.toMatch(/^(bun|ssh|psql) /m);
  });
  for (const failure of ["git", "build", "restart", "health"]) {
    it(`behält den alten aktiven Stand und Einstellungen bei ${failure}-Fehler`, () => {
      const result = runDeploy(failure);
      expect(result.status).not.toBe(0);
      expect(result.active).toBe(result.old);
      expect(result.env).toBe(result.settings);
      expect(result.serverEnv).toBe(result.settings);
      expect(result.stdout).not.toContain("NEUE VERSION AKTIV");
      if (failure === "git" || failure === "build") expect(result.log).not.toContain("systemctl restart");
      else expect(result.log.match(/systemctl restart/g)).toHaveLength(2);
    });
  }
});
