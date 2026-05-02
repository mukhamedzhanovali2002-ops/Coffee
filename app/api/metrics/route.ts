import { NextResponse } from 'next/server'

export async function GET() {
  const now = Date.now()
  const uptimeSeconds = Math.floor(process.uptime())

  const body = [
    '# HELP coffeehouse_app_up CoffeeHouse app availability (1 = up).',
    '# TYPE coffeehouse_app_up gauge',
    'coffeehouse_app_up 1',
    '# HELP coffeehouse_app_uptime_seconds Process uptime in seconds.',
    '# TYPE coffeehouse_app_uptime_seconds counter',
    `coffeehouse_app_uptime_seconds ${uptimeSeconds}`,
    '# HELP coffeehouse_app_timestamp_ms Current server timestamp in milliseconds.',
    '# TYPE coffeehouse_app_timestamp_ms gauge',
    `coffeehouse_app_timestamp_ms ${now}`,
  ].join('\n')

  return new NextResponse(`${body}\n`, {
    status: 200,
    headers: {
      'Content-Type': 'text/plain; version=0.0.4; charset=utf-8',
      'Cache-Control': 'no-store, must-revalidate',
    },
  })
}
