// Source objects can also be passed straight to Wanderlust src/cast.js applyClip().
import * as T from 'three'
export function decode(meta, data) {
  const [frames, count] = new Uint32Array(data, 0, 2)
  if (
    frames < 2 ||
    frames !== meta.frames ||
    count !== meta.bones.length ||
    data.byteLength !== 8 + frames * (12 + 8 * count)
  )
    throw Error('Motion header does not match the manifest')
  return {
    ...meta,
    bones: meta.bones.map((n) => n.replaceAll(' ', '_')),
    root: new Float32Array(data, 8, frames * 3),
    turns: new Int16Array(data, 8 + frames * 12, frames * count * 4),
  }
}
export async function library(base = new URL('./', import.meta.url)) {
  const read = async (path) => {
    const response = await fetch(new URL(path, base))
    if (!response.ok) throw Error(path + ' ' + response.status)
    return response
  }
  const [cast, social, boxing, moves] = await Promise.all(
    ['cast/rocketbox', 'motion/social', 'motion/boxing', 'motion/moves'].map(
      async (name) => (await read(name + '.json')).json(),
    ),
  )
  const clips = { ...social, ...boxing }
  for (const [k, m] of Object.entries(cast.clips))
    clips[k] = { ...m, group: 'Originals', actor: k[0], title: k.slice(2) }
  return {
    cast,
    clips,
    moves,
    async load(k) {
      if (!Object.hasOwn(clips, k)) throw Error('Unknown motion ' + k)
      return decode(
        clips[k],
        await (
          await read(
            (Object.hasOwn(cast.clips, k) ? 'cast' : 'motion') +
              '/clip_' +
              k +
              '.bin',
          )
        ).arrayBuffer(),
      )
    },
  }
}
// For Three applications using AnimationMixer instead of direct sampling.
export function toAnimationClip(key, source) {
  const { frames, duration, bones, root, turns } = source
  const times = Float32Array.from(
    { length: frames },
    (_, i) => (i * duration) / (frames - 1),
  )
  const tracks = [new T.VectorKeyframeTrack('Bip01.position', times, root)]
  const q = new T.Quaternion()
  bones.forEach((name, j) => {
    if (name === 'MotionExtractionHelper') return
    const values = new Float32Array(4 * frames)
    for (let i = 0; i < frames; i++)
      q.fromArray(turns, (i * bones.length + j) * 4)
        .normalize()
        .toArray(values, 4 * i)
    tracks.push(
      new T.QuaternionKeyframeTrack(name + '.quaternion', times, values),
    )
  })
  return new T.AnimationClip(key, duration, tracks)
}
// Construct before playback, then call immediately after each sample.
export function handFilter(model) {
  const fingers = [],
    sides = []
  model.traverse((n) => {
    if (n.isBone && n.name.includes('Finger'))
      fingers.push([n, n.quaternion.clone()])
  })
  for (const s of ['L', 'R'])
    sides.push(
      ['Forearm', 'Hand', 'Finger2'].map((n) =>
        model.getObjectByName('Bip01_' + s + '_' + n),
      ),
    )
  const a = new T.Vector3(),
    b = a.clone(),
    c = a.clone(),
    delta = new T.Quaternion(),
    parent = delta.clone(),
    identity = delta.clone()
  const changed = [
    ...fingers.map(([n]) => n),
    ...sides.map((row) => row[1]).filter(Boolean),
  ]
  const saved = changed.map((n) => n.quaternion.clone())
  let modified = false
  function adjust(limit = 30, release = 0) {
    changed.forEach((n, i) => saved[i].copy(n.quaternion))
    modified = true
    for (const [arm, hand, tip] of sides) {
      if (!arm || !hand || !tip) continue
      hand.getWorldPosition(b)
      arm.getWorldPosition(a).subVectors(b, a).normalize()
      tip.getWorldPosition(c).sub(b).normalize()
      const bend = T.MathUtils.radToDeg(c.angleTo(a))
      if (bend <= limit) continue
      hand.parent.getWorldQuaternion(parent)
      delta
        .setFromUnitVectors(c, a)
        .slerp(identity, limit / bend)
        .multiply(parent)
        .premultiply(parent.invert())
      hand.quaternion.premultiply(delta).normalize()
    }
    if (release)
      for (const [n, rest] of fingers) n.quaternion.slerp(rest, release)
  }
  // Restoring only filtered bones also handles paused or constant AnimationMixer tracks.
  adjust.restore = () => {
    if (modified) changed.forEach((n, i) => n.quaternion.copy(saved[i]))
    modified = false
  }
  return adjust
}
