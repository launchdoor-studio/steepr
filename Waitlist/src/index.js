const maxBodyBytes = 2048
const emailPattern = /^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$/
const sourcePattern = /^\/[a-z0-9/-]{0,80}$/

const reply = (env, status, body) =>
  Response.json(body, {
    status,
    headers: { 'Access-Control-Allow-Origin': env.ALLOWED_ORIGIN, Vary: 'Origin', 'Cache-Control': 'no-store' }
  })

const join = async (request, env) => {
  if (new URL(request.url).pathname !== '/') return reply(env, 404, { error: 'not-found' })
  if (request.method !== 'POST') return reply(env, 405, { error: 'method' })
  if (request.headers.get('Origin') !== env.ALLOWED_ORIGIN) return reply(env, 403, { error: 'origin' })

  const length = Number(request.headers.get('Content-Length'))
  if (!length || length > maxBodyBytes) return reply(env, 413, { error: 'size' })

  const { success } = await env.LIMITER.limit({ key: request.headers.get('CF-Connecting-IP') ?? 'unknown' })
  if (!success) return reply(env, 429, { error: 'busy' })

  const form = new URLSearchParams(await request.text())
  // People never see this field, so only bots fill it in. Let them think it worked.
  if (form.get('website')) return reply(env, 200, { ok: true })

  const email = (form.get('email') ?? '').trim().toLowerCase()
  if (email.length > 254 || !emailPattern.test(email)) return reply(env, 400, { error: 'email' })

  const source = form.get('source') ?? ''
  // Joining twice gets the same answer, so nobody can check who is on the list.
  await env.DB.prepare('INSERT INTO signups (email, source) VALUES (?, ?) ON CONFLICT (email) DO NOTHING')
    .bind(email, sourcePattern.test(source) ? source : 'direct')
    .run()
  return reply(env, 200, { ok: true })
}

export default {
  async fetch(request, env) {
    try {
      return await join(request, env)
    } catch (error) {
      console.error(JSON.stringify({ message: 'signup failed', error: error.message }))
      return reply(env, 500, { error: 'server' })
    }
  }
}
