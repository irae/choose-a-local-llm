import { readFileSync, existsSync, globSync } from 'node:fs'
import { defineConfig } from 'vitepress'

const setupFiles = globSync('data/setups/*/models.json').sort()
const setups = setupFiles
  .map((f) => JSON.parse(readFileSync(f, 'utf8')))
  .sort((a, b) => (a.order ?? 999) - (b.order ?? 999) || a.hardwareSlug.localeCompare(b.hardwareSlug))
const binaries = JSON.parse(readFileSync('data/binaries.json', 'utf8'))

const modelMeta = new Map()
for (const s of setups) {
  for (const [slug, m] of Object.entries(s.models || {})) {
    const matchRow = (s.rows || []).find((r) => r.config?.startsWith(m.rowMatch) && r.spec?.base)
    const prev = modelMeta.get(slug) || { text: '', wave: 'old', archived: false, lastTested: '' }
    modelMeta.set(slug, {
      text: prev.text || matchRow?.spec?.base || slug,
      wave: prev.wave === 'new' || m.wave === 'new' ? 'new' : 'old',
      archived: prev.archived || Boolean(m.archived),
      lastTested: (m.lastTested || '') > prev.lastTested ? m.lastTested : prev.lastTested,
    })
  }
}
const byLastTest = (a, b) =>
  (b[1].lastTested || '').localeCompare(a[1].lastTested || '') || a[1].text.localeCompare(b[1].text)
const toSidebarItem = ([slug, m]) => ({ text: m.text, link: `/models/${slug}` })
const allModelEntries = [...modelMeta.entries()].sort(byLastTest)
const newWaveEntries = allModelEntries.filter(([, m]) => !m.archived && m.wave === 'new').map(toSidebarItem)
const oldEntries = allModelEntries.filter(([, m]) => !m.archived && m.wave !== 'new').map(toSidebarItem)
const archivedEntries = allModelEntries.filter(([, m]) => m.archived).map(toSidebarItem)

const setupSidebarItems = setups.map((s) => {
  const slug = s.hardwareSlug
  const items = [{ text: 'Overview & picks', link: `/setups/${slug}/` }]
  if (existsSync(`site/setups/${slug}/archive.md`)) {
    items.push({ text: 'Archive & retired', link: `/setups/${slug}/archive` })
  }
  return {
    text: s.hardwareName || slug,
    collapsed: false,
    items,
  }
})

export default defineConfig({
  title: 'Choosing a local coding LLM',
  description:
    'Measured decode speed, context limits, coding quality, and agent performance for local coding LLMs across real hardware.',
  base: '/choose-a-local-llm/',
  vite: {
    server: {
      allowedHosts: true,
    },
  },
  cleanUrls: true,
  sitemap: { hostname: 'https://irae.github.io/choose-a-local-llm/' },
  lastUpdated: true,
  themeConfig: {
    search: { provider: 'local' },
    nav: [
      { text: 'Home', link: '/' },
      {
        text: 'Setups',
        items: setups.map((s) => ({
          text: s.hardwareName || s.hardwareSlug,
          link: `/setups/${s.hardwareSlug}/`,
        })),
      },
      { text: 'Models', link: '/models/' },
      { text: 'Benchmarks', link: '/benchmarks/' },
      { text: 'Method', link: '/method/' },
    ],
    sidebar: [
      { text: 'Home', link: '/' },
      {
        text: 'Setups',
        collapsed: false,
        items: setupSidebarItems,
      },
      {
        text: 'Models',
        collapsed: false,
        items: [
          { text: 'All models', link: '/models/' },
          { text: 'New wave', collapsed: false, items: newWaveEntries },
          { text: 'Old', collapsed: false, items: oldEntries },
          { text: 'Archived', collapsed: true, items: archivedEntries },
        ],
      },
      {
        text: 'Benchmarks',
        collapsed: false,
        items: [
          { text: 'Overview & Compute Ledger', link: '/benchmarks/' },
          { text: 'Decode Speed', link: '/benchmarks/decode-speed' },
          { text: 'HumanEval+', link: '/benchmarks/evalplus' },
          { text: 'Mendel', link: '/benchmarks/mendel' },
          { text: `Model Files (${binaries.length})`, link: '/files/' },
        ],
      },
      {
        text: 'Studies',
        collapsed: false,
        items: [
          { text: 'Qwen4 Experts Placement', link: '/studies/qwen4-experts-placement' },
        ],
      },
      {
        text: 'Method',
        collapsed: true,
        items: [
          { text: 'Overview & Funnel', link: '/method/' },
          { text: 'Speed & Memory', link: '/method/speed-and-memory' },
          { text: 'Coding Quality', link: '/method/quality' },
          { text: 'Agent Coding', link: '/method/agent-coding' },
        ],
      },
    ],
    socialLinks: [
      { icon: 'github', link: 'https://github.com/irae/choose-a-local-llm' },
    ],
    outline: [2, 3],
    footer: {
      message:
        'Measured and written by <a href="https://github.com/irae">Irae Carvalho</a>. Source on <a href="https://github.com/irae/choose-a-local-llm">GitHub</a>.',
      copyright: 'Copyright © 2026 <a href="https://github.com/irae">Irae Carvalho</a>',
    },
  },
})
