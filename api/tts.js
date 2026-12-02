// Vercel Serverless Function: /api/tts
// Proxies ElevenLabs TTS requests server-side so ELEVENLABS_API_KEY stays
// secret in Vercel Environment Variables and never ships in the Flutter Web bundle.

const VOICE_MAP = {
  barnaby: { voiceId: 'onwK4e9ZLuTAKqWW03F9', stability: 0.38, style: 0.55 },
  biscuit: { voiceId: 'VR6AewLTigWG4xSOukaG', stability: 0.35, style: 0.60 },
  pug: { voiceId: 'jBpfuIE2acCO8z3wKNLl', stability: 0.30, style: 0.65 },
  anubis: { voiceId: 'N2lVS1w4EtoT3dr4eOWO', stability: 0.42, style: 0.50 },
  rex: { voiceId: 'TxGEqnHWrfWFTfGW9XjX', stability: 0.40, style: 0.55 },
  frost: { voiceId: 'ErXwobaYiN019PkySvjV', stability: 0.35, style: 0.55 },
  bramble: { voiceId: 'MF3mGyEYCl7XYWbV9V6O', stability: 0.34, style: 0.60 },
  koda: { voiceId: 'yoZ06aMxZJJ28mfd3POQ', stability: 0.48, style: 0.45 },
  sunny: { voiceId: 'EXAVITQu4vr4xnSDxMaL', stability: 0.35, style: 0.60 },
  anchor: { voiceId: 'ODq5zmih8GrVes37Dizd', stability: 0.36, style: 0.58 },
  celeste: { voiceId: '21m00Tcm4TlvDq8ikWAM', stability: 0.45, style: 0.50 },
  chronos: { voiceId: 'pNInz6obpgDQGcFmaJgB', stability: 0.45, style: 0.55 },
  hachi: { voiceId: 'IKne3meq5aSn9XLyUdCD', stability: 0.38, style: 0.52 },
};

function pickVoiceConfig(speaker = '', voiceStyle = 'wizard') {
  const key = String(speaker).toLowerCase();
  for (const [token, cfg] of Object.entries(VOICE_MAP)) {
    if (key.includes(token)) return cfg;
  }
  if (voiceStyle === 'muscular') return VOICE_MAP.biscuit;
  if (voiceStyle === 'playful') return VOICE_MAP.pug;
  return VOICE_MAP.barnaby;
}

module.exports = async function handler(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    return res.status(204).end();
  }
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const apiKey = process.env.ELEVENLABS_API_KEY;
  if (!apiKey) {
    return res.status(503).json({ error: 'ELEVENLABS_API_KEY not configured' });
  }

  try {
    const body = typeof req.body === 'string' ? JSON.parse(req.body) : (req.body || {});
    const text = String(body.text || '').trim();
    if (!text) {
      return res.status(400).json({ error: 'Missing text' });
    }
    const { voiceId, stability, style } = pickVoiceConfig(
      body.speaker,
      body.voiceStyle,
    );

    const upstream = await fetch(
      `https://api.elevenlabs.io/v1/text-to-speech/${voiceId}?output_format=mp3_44100_128`,
      {
        method: 'POST',
        headers: {
          'xi-api-key': apiKey,
          'Content-Type': 'application/json',
          Accept: 'audio/mpeg',
        },
        body: JSON.stringify({
          text,
          model_id: 'eleven_multilingual_v2',
          voice_settings: {
            stability,
            similarity_boost: 0.78,
            style,
            use_speaker_boost: true,
          },
        }),
      },
    );

    if (!upstream.ok) {
      const errText = await upstream.text().catch(() => '');
      return res.status(upstream.status).json({
        error: 'ElevenLabs TTS failed',
        detail: errText.slice(0, 200),
      });
    }

    const audioBuffer = Buffer.from(await upstream.arrayBuffer());
    res.setHeader('Content-Type', 'audio/mpeg');
    res.setHeader('Cache-Control', 'public, max-age=86400, s-maxage=86400');
    return res.status(200).send(audioBuffer);
  } catch (err) {
    return res.status(500).json({ error: String(err) });
  }
};
