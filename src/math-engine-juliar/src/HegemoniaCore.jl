module HegemoniaCore

using DifferentialEquations
using Statistics
using Printf

include("cusp_r_bridge.jl")
include("sde_solver.jl")

using .CuspRBridge
using .SdeSolver

function run_autopoietic_loop(; num_particles=500, total_steps=50, dt=0.1)
	println("====================================================")
	println("   Hegemonia Core: Autopoietic Loop (Julia x R)")
	println("====================================================")

	r_script_path = joinpath(@__DIR__, "..", "R", "cusp_fit.R")
	init_r_environment(r_script_path)

	x_particles = randn(num_particles)
	params = CuspParams(0.1, 0.5, 0.3)

	println("[Julia] Started with $(num_particles) particles.")
	println("---------------------------------------------------")

	for step in 1:total_steps
		step_sde_ensemble!(x_particles, params, dt)

		alpha_new, beta_new = estimate_macro_parameters!(x_particles)

		if !isnan(alpha_new) && !isnan(beta_new)
			params.alpha = 0.8 * params.alpha + 0.2 * alpha_new
			params.beta = 0.8 * params.beta + 0.2 * beta_new
		end

		mean_x = mean(x_particles)
		var_x = var(x_particles)

		if step % 5 == 0 || step == 1
			@printf("[Step %03d] Mean(X): %6.3f | Var(X): %6.3f | Dynamic Potential: [alpha = %6.3f, beta = %6.3f]\n",
							step, mean_x, var_x, params.alpha, params.beta)
		end
	end

	println("-------------------------------------------------------")
	println("[Julia x R] Autopoietic Loop execution complete.")
end

end # module

if abspath(PROGRAM_FILE) == @__FILE__
	using Printf
	HegemoniaCore.run_autopoietic_loop()
end


