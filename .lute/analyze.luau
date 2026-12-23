local process = require("@std/process")

local CodeQuality = require("@lpm/code-quality@v0.11.0")
local cli = require("@lpm/batteries@v1.0.1-nightly.20261219/cli")
local log = require("@scripts/lib/log")
local project = require("@repo/project")
local run = require("@root/run")
local stopwatch = require("@root/stopwatch")

local failures: { string } = {}

local args = cli.parser()

args:add("include-build", "flag", {
	help = "Includes the build in analysis",
})

args:parse({ ... })

local function catchFailure(job: string, callback: () -> ())
	local ok, err = pcall(function()
		callback()
		return nil
	end)

	if not ok then
		print(err)
		table.insert(failures, job)
	end
end

local elapsed = stopwatch(function()
	log.info("linting with CodeQuality...")
	catchFailure("code-quality", function()
		CodeQuality.lint(project.FOLDERS_TO_LINT)
	end)

	log.info("checking formatting with Stylua...")
	catchFailure("stylua", function()
		run("stylua", { "--check", table.unpack(project.FOLDERS_TO_LINT) }, {
			display = true,
		})
	end)

	log.info("analyzing Luau source...")
	catchFailure("luau-lsp", function()
		run("luau-lsp", {
			"analyze",
			"--settings=./.vscode/settings.json",
			project.SOURCE_PATH,
			project.SCRIPTS_PATH,
		}, {
			display = true,
		})
	end)

	if args:has("include-build") then
		log.info("analyzing built source...")
		catchFailure("luau-lsp", function()
			run("luau-lsp", {
				"analyze",
				"--settings=./.vscode/settings.json",
				project.BUILD_PATH,
			}, {
				display = true,
			})
		end)
	end

	if #failures > 0 then
		local failedJobs: string
		if #failures > 2 then
			local last = table.remove(failures, #failures)
			failedJobs = `{table.concat(failures, ", ")}, and {last}`
		else
			failedJobs = failures[1]
		end

		log.err(`one or more analysis steps failed: {failedJobs}`)
		process.exit(1)
	end
end)

log.info(`successfully completed analysis in {elapsed}ms`)
