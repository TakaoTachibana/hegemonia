module CuspRBridge

using RCall
using Base.Threads

export init_r_environment, estimate_macro_parameters!

const r_lock = ReentrantLock()

function init_r_environment(r_script_path::String)
	lock(r_lock) do
		R"suppressPackageStartupMessages(library(cusp))"
		R"source($r_script_path)"
	end
	println("[Julia x R Bridge] R environment and cusp model initialized.")
end

function estimate_macro_parameters!(x_data::Vector{Float64})::Tuple{Float64, Float64}
	alpha_val = 0.0
	beta_val = 0.0

	lock(r_lock) do
		@rput x_data
		R"res <- fit_cusp_parameters(x_data)"
		@rget res

		alpha_val = Float64(res[1])
		beta_val = Float64(res[2])
	end

	return (alpha_val, beta_val)
end

end # module

