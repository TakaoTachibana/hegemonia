import * as THREE from 'three';

export class CuspSurfaceRenderer {
	private scene: THREE.Scene;
	private camera: THREE.PerspectiveCamera;
	private renderer: THREE.WebGLRenderer;
	private surfaceMesh: THREE.Mesh;
	private geometry: THREE.PlaneGeometry;
	private particleSystem: THREE.Points;
	private particlePositions: Float32Array;

	private alpha: number = 0.0;
	private beta: number = 0.5;
	private numParticles: number = 500;

	constructor(container: HTMLElement) {
		this.scene = new THREE.Scene();
		this.scene.fog = new THREE.FogExp2(0x05050a, 0.03);

		this.camera = new THREE.PerspectiveCamera(60, window.innerWidth / window.innerHeight, 0.1, 1000);
		this.camera.position.set(0, 8, 12);
		this.camera.lookAt(0, 0, 0);

		this.renderer = new THREE.WebGLRenderer({ antialias: true });
		this.renderer.setSize(window.innerWidth, window.innerHeight);
		this.renderer.setPixelRatio(window.devicePixelRatio);
		container.appendChild(this.renderer.domElement);

		this.initLights();
		this.initSurface();
		this.initParticles();

		window.addEventListener('resize', () => this.onWindowResize());
	}

	private initLights(): void {
		const ambientLight = new THREE.AmbientLight(0xffffff, 0.4);
		this.scene.add(ambientLight);

		const dirLight = new THREE.DirectionalLight(0x00ffcc, 1.2);
		dirLight.position.set(5, 10, 7);
		this.scene.add(dirLight);

		const pointLight = new THREE.PointLight(0xff0055, 2, 20);
		pointLight.position.set(0, 2, 0);
		this.scene.add(pointLight);
	}

	private initSurface(): void {
		this.geometry = new THREE.PlaneGeometry(8, 8, 80, 80);
		this.geometry.rotateX(-Math.PI / 2);

		const material = new THREE.MeshStandardMaterial({
			color: 0x0a192f,
			wireframe: true,
			roughness: 0.2,
			metalness: 0.8,
			emissive: 0x001122,
		});

		this.surfaceMesh = new THREE.Mesh(this.geometry, material);
		this.scene.add(this.surfaceMesh);
	}

	private initParticles(): void {
		const pGeometry = new THREE.BufferGeometry();
		this.particlePositions = new Float32Array(this.numParticles * 3);

		for (let i = 0; i < this.numParticles; i++) {
			this.particlePositions[i * 3] = (Math.random() - 0.5) * 4;
			this.particlePositions[i * 3 + 1] = 0;
			this.particlePositions[i * 3 + 2] = 0;
		}

		pGeometry.setAttribute('position', new THREE.BufferAttribute(this.particlePositions, 3));

		const pMaterial = new THREE.PointsMaterial({
			color: '#ff0055',
			size: 0.15,
			transparent: true,
			opacity: 0.9,
		});

		this.particleSystem = new THREE.Points(pGeometry, pMaterial);
		this.scene.add(this.particleSystem);
	
	}

	public updateState(alpha: number, beta: number, particles: number[]): void {
		this.alpha = alpha;
		this.beta = beta;

		const posAttr = this.geometry.attributes.position;
		for (let i = 0; i < posAttr.count; i++) {
			const x = posAttr.getX(i);
			const z = posAttr.getZ(i);

			const v = 0.25 * Math.pow(x, 4) - 0.5 * this.beta * Math.pow(x, 2) - this.alpha * x;
			posAttr.setY(i, -v * 0.5);
		}
		posAttr.needsUpdate = true;
		this.geometry.computeVertexNormals();

		if (particles && particles.length > 0) {
			const pPos = this.particleSystem.geometry.attributes.position;
			for (let i = 0; i < Math.min(particles.length, this.numParticles); i++) {
				const x = particles[i];
				const v = 0.25 * Math.pow(x, 4) - 0.5 * this.beta * Math.pow(x, 2) - this.alpha * x;

				pPos.setX(i, x);
				pPos.setY(i, -v * 0.5 + 0.1);
				pPos.setZ(i, (Math.random() - 0.5) * 0.5);
			}
			pPos.needsUpdate = true;
		}
	}

	public render(): void {
		this.scene.rotation.y += 0.002;
		this.renderer.render(this.scene, this.camera);
	}

	private onWindowResize(): void {
		this.camera.aspect = window.innerWidth / window.innerHeight;
		this.camera.updateProjectionMatrix();
		this.renderer.setSize(window.innerWidth, window.innerHeight);
	}
}


