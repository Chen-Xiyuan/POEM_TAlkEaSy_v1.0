
# =============================================================================
# scripts/run_TAlkEaSy_singlerun.jl
# =============================================================================

import Pkg

Pkg.activate(normpath(joinpath(@__DIR__, "..")))

import API_TAlkEaSy
using Sundials
using CSV

# -----------------------------------------------------------------------------
# run time setting
# -----------------------------------------------------------------------------

whenstart = -1500.0e6                

whenend   = 0.0e6                      

# -----------------------------------------------------------------------------
# solver time step setting
# -----------------------------------------------------------------------------

saveat = 1.0e6                         
dtmax  = 1.0e6
reltol = 1.0e-4
abstol = 1.0e-4

# -----------------------------------------------------------------------------
# forcings path
# -----------------------------------------------------------------------------

forcing_dir = normpath(joinpath(@__DIR__, "..", "forcings"))

# -----------------------------------------------------------------------------
# forcing file choose
# -----------------------------------------------------------------------------

forcing_files = API_TAlkEaSy._forcing_files()

# -----------------------------------------------------------------------------
# initialize and configuration
# -----------------------------------------------------------------------------

inputs = API_TAlkEaSy.build_TAlkEaSy_inputs(
    forcing_dir   = forcing_dir,
    forcing_files = forcing_files,
    whenstart = whenstart,
    whenend   = whenend,
    verbose   = true,
)

# -----------------------------------------------------------------------------
# solver
# -----------------------------------------------------------------------------

solution = API_TAlkEaSy.DAE_solver(

    API_TAlkEaSy.TAlkEaSy_DAE!,
    inputs.initial_derivative_guess,
    inputs.initial_state,
    inputs.time_span,
    inputs.context;
    differential_vars = inputs.differential_vars,
    solver = Sundials.IDA(linear_solver = :LapackDense, use_linesearch_ic = false),
    saveat = saveat,
    dtmax  = dtmax,
    reltol = reltol,
    abstol = abstol,

)

@info "Solve finished" retcode=solution.retcode nsteps=length(solution.t)

if !API_TAlkEaSy.solution_successful(solution)

    error("TAlkEaSy 1-box DAE solve failed; retcode = $(solution.retcode).")

end

TAlkEaSy_run = API_TAlkEaSy.make_run_result(solution, inputs, API_TAlkEaSy.output_variables)


# -----------------------------------------------------------------------------
# general plot 
# -----------------------------------------------------------------------------

include(joinpath(@__DIR__, "plot_TAlkEaSy_singlerun.jl"))

singlerun_save_pdf = false    
singlerun_pdf_dir = normpath(joinpath(@__DIR__, "..", "results"))
singlerun_pdf_prefix = "TAlkEaSy_singlerun"

plot_TAlkEaSy_singlerun(

    TAlkEaSy_run.state;
    pages = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16],

    xlim  = (-600.0e6, 0.0e6),                    

    xticks = -600.0e6:100.0e6:0.0e6,              

    use_time_myr = false,
    show = true,
    save_pdf = singlerun_save_pdf,
    pdf_dir = singlerun_pdf_dir,
    pdf_prefix = singlerun_pdf_prefix,
    
)


