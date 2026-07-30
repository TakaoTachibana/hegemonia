module HegemoniaCore

using DifferentialEquations
using Statistics
using Printf

include("cusp_r_bridge.jl")
include("sde_solver.jl")
include("csd_shm_reader.jl")

using .CuspRBridge
using .SdeSolver
using .CsdShmReader

function run_autopoietic_loop(; num_particles=500, total_steps=50, dt=0.1)
	println("====================================================")
	println("   Hegemonia Core: Autopoietic Loop (Julia x R)")
	println("====================================================")

	r_script_path = joinpath(@__DIR__, "..", "R", "cusp_fit.R")
	init_r_environment(r_script_path)

	x_particles = randn(num_particles)
	params = CuspParams(0.1, 0.5, 0.3)

	shm_path = "/dev/shm/hegemonia_csd.dat"
	println("[Julia x R] Waiting for Shared Memory ($(shm_path))...")
	flush(stdout)

	while !isfile(shm_path)
		sleep(0.5)
	end

	shm_reader = ShmReader()
	println("[Julia x R] Connected! Running real-time loop... (Ctrl+C to stop)")

	println("---------------------------------------------------")

	step = 0
	last_seq = UInt64(0)

	while true
		step += 1

		metrics = read_latest_metrics(shm_reader)

		if metrics.sequence != last_seq
			last_seq = metrics.sequence

			params.alpha = 0.8 * params.alpha + 0.2 * (metrics.ar1 * 2.0)
			params.beta = 0.8 * params.beta + 0.2 * (metrics.variance / 1e6)
		end

		step_sde_ensemble!(x_particles, params, dt)

		if step % 5 == 0
			alpha_new, beta_new = estimate_macro_parameters!(x_particles)

			if !isnan(alpha_new) && !isnan(beta_new)
				params.alpha = 0.8 * params.alpha + 0.2 * alpha_new
				params.beta = 0.8 * params.beta + 0.2 * beta_new
			end
		end

		mean_x = mean(x_particles)
		var_x = var(x_particles)

		if step % 5 == 0 || step == 1
			@printf("[Seq %06d | Step %05d] Mean(X): %6.3f | Var(X): %6.3f | Dynamic Potential: [alpha = %6.3f, beta = %6.3f]\n",
							metrics.sequence, step, mean_x, var_x, params.alpha, params.beta)
			flush(stdout)
		end

		sleep(0.05)
	end
end

end # module

if abspath(PROGRAM_FILE) == @__FILE__
	using Printf
	HegemoniaCore.run_autopoietic_loop()
end


