import * as T from 'three'
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js'
import { OrbitControls } from 'three/addons/controls/OrbitControls.js'
import { library, toAnimationClip, handFilter } from './player.js'

const get = (id) => document.getElementById(id)
if (!location.pathname.endsWith('/motion/three/')) get('labs').hidden = true
const ui = Object.fromEntries(
  [
    'actor',
    'group',
    'motion',
    'play',
    'time',
    'rate',
    'natural',
    'sec',
    'note',
  ].map((k) => [k, get(k)]),
)
const renderer = new T.WebGLRenderer({ antialias: true })
renderer.setPixelRatio(Math.min(2, devicePixelRatio))
renderer.shadowMap.enabled = true
renderer.toneMapping = T.ACESFilmicToneMapping
renderer.toneMappingExposure = 1.18
document.body.append(renderer.domElement)
const scene = new T.Scene(),
  camera = new T.PerspectiveCamera(34, 1, 0.025, 55)
scene.background = new T.Color(0x10222c)
scene.fog = new T.Fog(0x10222c, 4.2, 11)
const controls = new OrbitControls(camera, renderer.domElement)
controls.target.set(0, 0.89, 0)
camera.position.set(1.22, 1.34, 4.14)
controls.minDistance = 0.2
controls.maxDistance = 7
controls.maxPolarAngle = Math.PI * 0.56
controls.update()
window.onresize = () => {
  renderer.setSize(innerWidth, innerHeight)
  camera.aspect = innerWidth / innerHeight
  camera.setViewOffset(
    innerWidth,
    innerHeight,
    innerWidth > 800 ? -100 : 0,
    0,
    innerWidth,
    innerHeight,
  )
  camera.updateProjectionMatrix()
}
window.onresize()
scene.add(new T.HemisphereLight(0xf2faff, 0xb88b69, 1.46))
const key = new T.DirectionalLight(0xffe7ce, 2.25)
key.position.set(-2, 4, 3)
key.castShadow = true
key.shadow.mapSize.set(1024, 1024)
key.shadow.normalBias = 0.009
Object.assign(key.shadow.camera, { left: -2, right: 2, bottom: -2, top: 2 })
scene.add(key)
const rim = new T.DirectionalLight(0x85e8ff, 3.6)
rim.position.set(1.5, 3, -3)
scene.add(rim)
const floor = new T.Mesh(
  new T.CircleGeometry(12, 128),
  new T.MeshStandardMaterial({ color: 0x1d303a, roughness: 0.68 }),
)
floor.rotation.x = -Math.PI / 2
floor.receiveShadow = true
scene.add(floor)
for (const r of [1.28, 1.31, 2.5]) {
  const ring = new T.Mesh(
    new T.RingGeometry(r, r + 0.006, 128),
    new T.MeshBasicMaterial({ color: 0x69b2ad }),
  )
  ring.rotation.x = -Math.PI / 2
  ring.position.y = 0.003
  scene.add(ring)
}
const loader = new GLTFLoader(),
  maps = new T.TextureLoader()
const { cast, clips, load } = await library()
async function avatar(id) {
  const v = cast.variants[id],
    key = v?.from ?? id
  const [gltf, ...textures] = await Promise.all([
    loader.loadAsync('./cast/' + key + '.glb'),
    ...[
      'body_color',
      'head_color',
      'opacity_color',
      'body_normal',
      'head_normal',
    ].map(async (part) => {
      const map = await maps.loadAsync(
        './cast/' + (v?.textures[part] ? id : key) + '_' + part + '.webp',
      )
      map.flipY = false
      if (part.endsWith('_color')) map.colorSpace = T.SRGBColorSpace
      return map
    }),
  ])
  const model = gltf.scene
  model.traverse((mesh) => {
    if (!mesh.isMesh) return
    const name = mesh.material.name
    const i = name.endsWith('opacity') ? 2 : name.endsWith('head') ? 1 : 0
    mesh.material.dispose()
    mesh.material = new T.MeshStandardMaterial({
      map: textures[i],
      normalMap: textures[i + 3] ?? null,
      roughness: 0.72,
      alphaTest: i === 2 ? 0.35 : 0,
      side: i === 2 ? T.DoubleSide : T.FrontSide,
    })
    mesh.castShadow = true
    mesh.frustumCulled = false
  })
  return model
}
function dispose(m) {
  m.traverse((o) => {
    if (o.isMesh) {
      o.geometry.dispose()
      o.material.map.dispose()
      o.material.normalMap?.dispose()
      o.material.dispose()
    }
  })
  m.removeFromParent()
}
let model,
  adjust,
  mixer,
  source,
  time = 0,
  playing = true,
  request = 0
function options(el, items, selected) {
  el.replaceChildren(...items.map(([value, label]) => new Option(label, value)))
  if (items.some(([key]) => key === selected)) el.value = selected
}
options(
  ui.actor,
  Object.keys({ ...cast.avatars, ...cast.variants }).map((k) => [
    k,
    k.toUpperCase() +
      '   /   ' +
      (cast.variants[k]?.label ?? cast.avatars[k].name.replaceAll('_', ' ')),
  ]),
  'm08',
)
const group = (m) => (m.style ? 'Boxing / ' + m.style : m.group)
options(
  ui.group,
  [...new Set(Object.values(clips).map(group))].map((k) => [k, k]),
  'Party',
)
async function change() {
  const token = ++request
  const actor = ui.actor.value,
    k = ui.motion.value
  ui.note.textContent = 'LOADING'
  const [next, track] = await Promise.all([
    model?.name === actor ? model : avatar(actor),
    load(k),
  ])
  if (token !== request) {
    if (next !== model && next.name !== actor) dispose(next)
    return
  }
  adjust?.restore()
  mixer?.stopAllAction()
  if (next !== model) {
    if (model) dispose(model)
    model = next
    model.name = actor
    scene.add(model)
    adjust = handFilter(model)
  }
  mixer = new T.AnimationMixer(model)
  mixer.clipAction(toAnimationClip(k, track)).play()
  source = track
  time = 0
  ui.note.textContent =
    (source.group === 'Boxing' ? 'CMU 14' : 'ROCKETBOX') +
    '  /  ' +
    source.frames +
    ' FRAMES'
  document.body.dataset.ready = actor
}
function populate() {
  const code = (cast.variants[ui.actor.value]?.from ?? ui.actor.value)[0]
  const current = ui.motion.value || 'm_dancing_cool'
  options(
    ui.motion,
    Object.entries(clips)
      .filter(
        ([, m]) =>
          group(m) === ui.group.value && [code, 'all'].includes(m.actor),
      )
      .map(([k, m]) => [k, m.title]),
    current.replace(/^[mf]_/, code + '_'),
  )
  return change()
}
ui.actor.onchange = ui.group.onchange = populate
ui.motion.onchange = change
function toggle(value) {
  playing = value
  ui.play.textContent = playing ? 'Pause' : 'Play'
}
ui.play.onclick = () => toggle(!playing)
ui.time.oninput = () => {
  if (source) {
    toggle(false)
    time = ui.time.value * (source.duration - 0.00001)
  }
}
await populate()
let last = performance.now()
renderer.setAnimationLoop((now) => {
  const dt = Math.max(0, Math.min(0.125, (now - last) / 1000))
  last = now
  if (playing) time = (time + dt * Number(ui.rate.value)) % source.duration
  // AnimationMixer may skip unchanged tracks. Restore bone transforms before filtering.
  adjust.restore()
  mixer.setTime(time)
  if (ui.natural.checked)
    adjust(
      source.group === 'Boxing' ? 15 : 30,
      ['Idle', 'Movement', 'Seat', 'Originals'].includes(source.group)
        ? 0.45
        : 0,
    )
  ui.time.value = time / source.duration
  ui.sec.value = time.toFixed(2) + ' s'
  renderer.render(scene, camera)
})
