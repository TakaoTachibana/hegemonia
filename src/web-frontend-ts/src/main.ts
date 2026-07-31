import { CuspSurfaceRenderer } from './renderers/cusp_surface_3d';

const container = document.getElementById('canvas-container')!;
const renderer = new CuspSurfaceRenderer(container);

const elStatus = document.getElementById('status')!;
const elAlpha = document.getElementById('val-alpha')!;
const elBeta = document.getElementById('val-beta')!;
const elMean = document.getElementById('val-mean')!;
const elVar = document.getElementById('val-var')!;

function connectWebSocket() {
	const ws = new WebSocket('ws://127.0.0.1:8081/ws');

	ws.onopen = () => {
		elStatus.textContent = 'LIVE STREAMING';
		elStatus.style.color = '#00ffcc';
	};

	ws.onmessage = (event) => {
		try {
			const data = JSON.parse(event.data);
			elAlpha.textContent = data.alpha.toFixed(3);
			elBeta.textContent = data.beta.toFixed(3);
			elMean.textContent = data.mean_x.toFixed(3);
			elVar.textContent = data.var_x.toFixed(3);

			renderer.updateState(data.alpha, data.beta, data.particles);
		} catch (e) {
			console.error('Failed to parse state frame: ', e);
		}
	};

	ws.onclose = () => {
		elStatus.textContent = 'DISCONNECTED (RETRYING...)';
		elStatus.style.color = '#ff0055';
		setTimeout(connectWebSocket, 2000);
	};
}

connectWebSocket();

function animate() {
	requestAnimationFrame(animate);
	renderer.render();
}

animate();




