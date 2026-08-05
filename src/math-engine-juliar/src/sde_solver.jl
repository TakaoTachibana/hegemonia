using Pkg

Pkg.activate(@__DIR__)

required_pkgs = ["StochasticDiffEq", "HTTP", "JSON3"]
for pkg in required_pkgs
	if !haskey(Pkg.project().dependencies, pkg)
		println("[Julia Setup] Installing missing package: $pkg...")
		Pkg.add(pkg)
	end
end

module SdeSolver

using DifferentialEquations
using StochasticDiffEq
using Statistics

export CuspParams, step_sde_ensemble!

mutable struct CuspParams
	alpha::Float64
	beta::Float64
	sigma::Float64
end

function cusp_drift!(dx, x, p::CuspParams, t)
	@inbounds for i in eachindex(x)
		dx[i] = p.alpha + p.beta *  x[i] - (x[i]^3)
	end
end

function cusp_diffusion!(dx, x, p::CuspParams, t)
	@inbounds for i in eachindex(x)
		dx[i] = p.sigma
	end
end

function step_sde_ensemble!(x_curr::Vector{Float64}, params::CuspParams, dt::Float64)
	tspan = (0.0, dt)
	prob = SDEProblem(cusp_drift!, cusp_diffusion!, x_curr, tspan, params)

	sol = solve(prob, SRIW1(), dt=0.01, adaptive=true, save_everystep=false)

	x_curr .= sol.u[end]
	return x_curr
end

end # module

