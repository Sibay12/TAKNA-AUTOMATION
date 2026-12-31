import * as THREE from 'three';

export function mountAvatar(canvas, mode = 'idle') {
  const scene = new THREE.Scene();
  scene.background = new THREE.Color('#101827');
  const camera = new THREE.PerspectiveCamera(34, 1, 0.1, 100);
  camera.position.set(0, 0.15, 5.2);
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: false });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.5));
  renderer.shadowMap.enabled = false;
  scene.add(new THREE.HemisphereLight(0xbdd7ff, 0x202033, 2.0));
  const key = new THREE.DirectionalLight(0xffffff, 2.2); key.position.set(2, 4, 5); scene.add(key);
  const group = new THREE.Group(); scene.add(group);
  const skin = new THREE.MeshStandardMaterial({ color: '#d7a17d', roughness: .72 });
  const dark = new THREE.MeshStandardMaterial({ color: '#18243a', roughness: .85 });
  const eyeMat = new THREE.MeshStandardMaterial({ color: '#101827' });
  const glow = new THREE.MeshStandardMaterial({ color: '#57d6c8', emissive: '#12645d', emissiveIntensity: .7 });
  const sphere = (x,y,z,sx,sy,sz,mat) => { const m = new THREE.Mesh(new THREE.SphereGeometry(1,24,18),mat); m.position.set(x,y,z); m.scale.set(sx,sy,sz); group.add(m); return m; };
  sphere(0,-1.35,0,.78,.95,.42,dark);
  sphere(0,.05,0,.76,.91,.62,skin);
  sphere(-.27,.2,.54,.075,.095,.055,eyeMat); sphere(.27,.2,.54,.075,.095,.055,eyeMat);
  const mouth = sphere(0,-.25,.57,.19,.035,.035,eyeMat);
  sphere(0,.88,0,.78,.22,.64,dark);
  const badge = sphere(0,-1.28,.42,.12,.12,.06,glow);
  let currentMode = mode, frame = 0;
  const resize = () => { const w=canvas.clientWidth||320, h=canvas.clientHeight||260; renderer.setSize(w,h,false); camera.aspect=w/h; camera.updateProjectionMatrix(); };
  const observer = new ResizeObserver(resize); observer.observe(canvas); resize();
  let raf;
  const tick = () => {
    frame += .025;
    group.position.y = Math.sin(frame*1.5)*.035;
    group.rotation.y = Math.sin(frame*.55)*.09;
    mouth.scale.y = currentMode === 'speaking' ? .06 + Math.abs(Math.sin(frame*8))*.14 : currentMode === 'typing' ? .035 : .025;
    badge.material.emissiveIntensity = currentMode === 'working' ? 1.7 : .6;
    renderer.render(scene,camera); raf=requestAnimationFrame(tick);
  }; tick();
  return { setMode(v){currentMode=v;}, destroy(){cancelAnimationFrame(raf);observer.disconnect();renderer.dispose();} };
}
