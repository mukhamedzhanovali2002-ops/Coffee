import { NextRequest, NextResponse } from 'next/server'

type AssistantRequest = {
  message: string
  context?: Record<string, unknown>
}

export async function POST(request: NextRequest) {
  try {
    const body = (await request.json()) as AssistantRequest
    if (!body.message || !body.message.trim()) {
      return NextResponse.json({ error: 'message is required' }, { status: 400 })
    }

    const webhookUrl = process.env.AI_ASSISTANT_WEBHOOK_URL
    const apiKey = process.env.AI_ASSISTANT_API_KEY

    if (!webhookUrl || !apiKey) {
      return NextResponse.json(
        {
          error:
            'AI integration is not configured. Set AI_ASSISTANT_WEBHOOK_URL and AI_ASSISTANT_API_KEY.',
        },
        { status: 500 }
      )
    }

    const upstreamResponse = await fetch(webhookUrl, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${apiKey}`,
      },
      body: JSON.stringify({
        source: 'coffeehouse-web',
        message: body.message,
        context: body.context ?? {},
      }),
      cache: 'no-store',
    })

    if (!upstreamResponse.ok) {
      const details = await upstreamResponse.text()
      return NextResponse.json(
        {
          error: 'AI provider request failed',
          status: upstreamResponse.status,
          details,
        },
        { status: 502 }
      )
    }

    const payload = await upstreamResponse.json()
    return NextResponse.json(payload, {
      headers: {
        'Cache-Control': 'no-store, must-revalidate',
      },
    })
  } catch (error) {
    console.error('AI assistant route error:', error)
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 })
  }
}
