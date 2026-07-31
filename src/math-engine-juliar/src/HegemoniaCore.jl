module HegemoniaCore

using DifferentialEquations
using Statistics
using Printf
using HTTP
using JSON3

include("cusp_r_bridge.jl")
include("sde_solver.jl")
include("csd_shm_reader.jl")

using .CuspRBridge
using .SdeSolver
using .CsdShmReader

const ws_clients = Set{HTTP.WebSockets.WebSocket}()
const clients_lock = ReentrantLock()

# --- WebSocket サーバー起動 ---
function start_websocket_server(port=8081)
	@async errormonitor(
		HTTP.listen("0.0.0.0", port) do http::HTTP.Stream
			target_path = HTTP.URI(http.message.target).path
			
			if target_path == "/ws"
				upgrade_hdr = HTTP.header(http.message, "Upgrade")
				conn_hdr = HTTP.header(http.message, "Connection")

				# Upgrade ヘッダー判定 (大文字小文字無視 + HTTP.jl の標準判定)
				if lowercase(upgrade_hdr) == "websocket" || HTTP.WebSockets.isupgrade(http.message)
					try
						# check_origin に (origin) -> true を指定して Cross-Origin (ポート3000 vs 8081) を全許可
						HTTP.WebSockets.upgrade(http; check_origin = (origin) -> true) do ws
							println("[Julia HTTP/WS] New client connected!")
							lock(clients_lock) do
								push!(ws_clients, ws)
							end
							try
								while !HTTP.WebSockets.isclosed(ws)
									try
										msg = HTTP.WebSockets.receive(ws)
									catch
										break
									end
								end
							finally
								println("[Julia HTTP/WS] Client disconnected.")
								lock(clients_lock) do
									delete!(ws_clients, ws)
								end
							end
						end
					catch e
						@error "[Julia HTTP/WS] Upgrade failed" exception=(e, catch_backtrace())
					end
				else
					println("[Julia HTTP/WS] Received non-WebSocket request on /ws (Upgrade='$(upgrade_hdr)', Connection='$(conn_hdr)')")
					HTTP.setstatus(http, 400)
					HTTP.startwrite(http)
				end
			else
				HTTP.setstatus(http, 404)
				HTTP.startwrite(http)
			end
		end
	)
	println("[Julia HTTP/WS] Server listening on ws://0.0.0.0:$(port)/ws")
end

# --- 全クライアントへ JSON データのブロードキャスト ---
function broadcast_state(alpha::Float64, beta::Float64, mean_x::Float64, var_x::Float64, particles::Vector{Float64})
	payload = JSON3.write((
		alpha = alpha,
		beta = beta,
		mean_x = mean_x,
		var_x = var_x,
		particles = particles[1:min(100, length(particles))]
	))

	lock(clients_lock) do
		dead_clients = Vector{HTTP.WebSockets.WebSocket}()
		for ws in ws_clients
			try
				if !HTTP.WebSockets.isclosed(ws)
					HTTP.WebSockets.send(ws, payload)
				else
					push!(dead_clients, ws)
				end
			catch
				push!(dead_clients, ws)
			end
		end
		for dead in dead_clients
			delete!(ws_clients, dead)
		end
	end
end

# --- メイン計算ループ ---
function run_autopoietic_loop(; num_particles=500, total_steps=50, dt=0.1)
	println("====================================================")
	println("   Hegemonia Core: Autopoietic Loop (Julia x R)")
	println("====================================================")

	start_websocket_server(8081)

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

		broadcast_state(params.alpha, params.beta, mean_x, var_x, x_particles)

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
	HegemoniaCore.run_autopoietic_loop()
end
