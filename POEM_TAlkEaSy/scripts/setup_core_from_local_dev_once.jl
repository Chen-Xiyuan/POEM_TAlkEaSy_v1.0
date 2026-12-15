
#### local environment setting

import Pkg
import TOML

let

    project_dir = normpath(joinpath(@__DIR__, ".."))

    core_dir = normpath(joinpath(project_dir, "..", "POEM_core"))

    core_file = joinpath(core_dir, "Project.toml")

    isfile(core_file) || error("Keep POEM_core and POEM_TAlkEaSy in the same folder.")

    project = TOML.parsefile(joinpath(project_dir, "Project.toml"))

    core_uuid = project["deps"]["POEMCore"]

    TOML.parsefile(core_file)["uuid"] == core_uuid ||
        error("POEM_core does not match the POEMCore dependency in Project.toml.")

    ####  check local path 
    versioned = joinpath(project_dir, "Manifest-v$(VERSION.major).$(VERSION.minor).toml")

    manifest = isfile(versioned) ? versioned : joinpath(project_dir, "Manifest.toml")

    local_core = false

    if isfile(manifest)

        info = TOML.parsefile(manifest)

        recorded = VersionNumber(get(info, "julia_version", "0.0.0"))

        entries = get(get(info, "deps", Dict()), "POEMCore", [])

        if (recorded.major, recorded.minor) != (VERSION.major, VERSION.minor)

            base = manifest * ".julia-$(recorded).bak"
            backup = base
            suffix = 1

            while ispath(backup)

                backup = base * "." * string(suffix)

                suffix += 1

            end

            mv(manifest, backup)

            @info "Saved the manifest for the previous Julia version" backup

        else

            local_core = any(entries) do entry

                path = get(entry, "path", "")

                get(entry, "uuid", "") == core_uuid && !isempty(path) &&

                    normpath(joinpath(project_dir, path)) == core_dir

            end

        end

    end



    Pkg.activate(project_dir)

    withenv("JULIA_PKG_PRECOMPILE_AUTO" => "0") do

        if local_core

            Pkg.resolve()

        else

            cd(project_dir) do

                Pkg.develop(path = "../POEM_core", preserve = Pkg.PRESERVE_ALL)

            end

        end

        Pkg.instantiate()

    end

    @info "TAlkEaSy is ready to run." project_dir

end
