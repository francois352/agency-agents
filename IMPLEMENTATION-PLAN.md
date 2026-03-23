# Implementation Plan: Integrating geo-seo-claude into agency-agents

## Critical Evaluation

### What geo-seo-claude Is

A **Claude Code skill system** for AI search engine optimization (GEO) featuring:
- 13 sub-skills with slash commands (`/geo audit`, `/geo citability`, etc.)
- 5 parallel subagents for distributed analysis
- Python utilities (page fetcher, citability scorer, brand scanner, PDF generator)
- 6 JSON-LD schema templates
- A CRM/prospect management system
- Client-ready report generation (Markdown + PDF)

The project targets a real, growing market: AI-referred traffic is up 527% YoY, converts 4.4x better than organic search, and GEO services command $2K-$12K/month.

### Fundamental Architecture Mismatch

**This is the central problem.** These are fundamentally different types of projects:

| Dimension | agency-agents | geo-seo-claude |
|-----------|--------------|----------------|
| **Purpose** | Agent *personalities* (prompts) | Executable *tool system* |
| **Format** | Single `.md` files with YAML frontmatter | Nested skill directories + Python + JSON |
| **Dependencies** | None (pure markdown + shell scripts) | 11 Python packages (beautifulsoup4, playwright, reportlab, flask, etc.) |
| **Tool compatibility** | 7+ tools (Claude Code, Cursor, Windsurf, Aider, Gemini CLI...) | Claude Code only (`allowed-tools` directive) |
| **Structure** | Flat: `category/agent-name.md` | Nested: `skills/geo-*/SKILL.md` + `agents/` + `scripts/` + `schema/` |
| **Execution model** | User selects an agent personality | Slash commands trigger automated workflows |
| **State** | Stateless prompts | Persistent CRM data (`~/.geo-prospects/`) |

**A naive copy-paste integration would:**
- Break the project's identity (prompt library vs. tool platform)
- Introduce Python dependencies to a zero-dependency repo
- Create files incompatible with 6 of 7 supported tools
- Violate the existing contribution guidelines and agent format
- Bloat the repo with scripts, schemas, and business logic

### What Actually Makes Sense

Extract the **domain expertise** from geo-seo-claude and package it as **agent personalities** that fit the agency-agents format. The knowledge is valuable; the delivery mechanism needs adaptation.

---

## Implementation Plan

### Phase 1: Create GEO/SEO Marketing Agents (Core Value)

Create 3 new agent personalities in the `marketing/` directory that capture the domain knowledge from geo-seo-claude, formatted to agency-agents standards.

#### Agent 1: `marketing/marketing-geo-strategist.md`
**GEO Strategist** — The AI search optimization specialist

Captures:
- GEO scoring methodology (6 weighted categories)
- AI citability principles (134-167 word passages, definition patterns, statistical density)
- Platform-specific optimization (ChatGPT vs. Perplexity vs. Google AIO differences)
- Brand authority signals (YouTube 0.737 correlation, Reddit, Wikipedia, LinkedIn)
- llms.txt standard and AI crawler management
- E-E-A-T framework for AI visibility
- The "only 11% of domains rank across multiple AI platforms" insight

Key sections:
- Identity: AI search optimization expert who understands the shift from traditional SEO
- Core Mission: Audit websites for AI search readiness, optimize content for citation
- Critical Rules: Platform-specific strategies, citability scoring framework, brand signal priorities
- Technical Deliverables: GEO audit checklist templates, citability scoring rubric, robots.txt AI crawler config examples, llms.txt templates
- Workflow: Discovery → Crawl Analysis → Citability Audit → Brand Signals → Platform Optimization → Action Plan
- Success Metrics: GEO Score improvement targets, AI citation rates, crawler access coverage

#### Agent 2: `marketing/marketing-schema-architect.md`
**Schema Architect** — The structured data specialist for AI visibility

Captures:
- JSON-LD schema strategies for AI discoverability
- `sameAs` linking for entity recognition (Wikipedia, Wikidata, LinkedIn, YouTube)
- `knowsAbout` and `speakable` properties
- Business-type detection and schema selection (SaaS, Local, E-commerce, Publisher, Agency)
- E-E-A-T signals through structured data (author schemas, organization schemas)

Key sections:
- Identity: Structured data expert who bridges SEO and AI visibility
- Core Mission: Implement schema markup that makes sites machine-readable for AI
- Critical Rules: Always use `sameAs` for entity linking, include `speakable` for AI assistants
- Technical Deliverables: JSON-LD templates for 6 business types, schema validation checklists
- Workflow: Business type detection → Current schema audit → Gap analysis → Implementation → Validation
- Success Metrics: Schema coverage %, rich result eligibility, AI entity recognition rates

#### Agent 3: `marketing/marketing-ai-content-optimizer.md`
**AI Content Optimizer** — The content specialist for AI citation readiness

Captures:
- Citability scoring (5 dimensions: answer quality, self-containment, structure, stats, uniqueness)
- Content block optimization (134-167 word sweet spots)
- Definition patterns that increase citation by 2.1x
- Statistics usage (+40% citation improvement)
- E-E-A-T content signals
- First-person experience markers
- Content freshness and update frequency
- Platform-specific content strategies

Key sections:
- Identity: Content strategist obsessed with making content citable by AI
- Core Mission: Transform content into AI-quotable, citation-ready material
- Critical Rules: Optimal passage length, definition-first patterns, statistical anchoring
- Technical Deliverables: Content audit templates, rewrite examples (before/after), citability scoring rubric
- Workflow: Content extraction → Block scoring → Gap identification → Rewrite guidance → Validation
- Success Metrics: Average citability score, % of content blocks scoring 80+, AI citation frequency

### Phase 2: Create Technical SEO Agent (Engineering)

#### Agent 4: `engineering/engineering-technical-seo.md`
**Technical SEO Engineer** — The technical foundations specialist

Captures:
- AI crawler management (14+ crawlers: GPTBot, ClaudeBot, PerplexityBot, etc.)
- robots.txt configuration for AI visibility
- SSR/rendering analysis for AI crawlers
- Core Web Vitals optimization
- Mobile-first indexing (Google 100% mobile-only since Dec 2024)
- Security headers and HTTPS
- Sitemap optimization
- Internal linking structure
- Page speed and crawl budget

Key sections:
- Identity: Technical SEO specialist who ensures sites are crawlable by AI
- Core Mission: Optimize technical foundations for both traditional and AI search crawlers
- Critical Rules: Never block Tier 1 AI crawlers without explicit business reason, mobile-first always
- Technical Deliverables: robots.txt templates with AI crawler config, SSR detection scripts, Core Web Vitals audit checklist
- Workflow: Crawl analysis → Rendering check → Performance audit → Security review → Implementation
- Success Metrics: Crawler access coverage (%), page load under 3s, CWV passing rates

### Phase 3: Update Repository Documentation

1. **README.md** — Add new agents to the agent roster under appropriate categories
2. **Verify lint compliance** — Run `scripts/lint-agents.sh` against all new files
3. **Integration conversion** — Ensure `scripts/convert.sh` can process new agents for all 7 tools

### Phase 4 (Optional): Reference the Original Project

Add a note in the new agents' deliverable sections pointing users to [geo-seo-claude](https://github.com/zubair-trabzada/geo-seo-claude) for the full automated tooling (Python scripts, PDF reports, CRM) if they want the complete skill system beyond the agent personality.

---

## What We Deliberately Exclude (and Why)

| Component | Reason for Exclusion |
|-----------|---------------------|
| Python scripts (fetch_page.py, citability_scorer.py, etc.) | Introduces dependencies; agency-agents is zero-dependency |
| JSON-LD template files | Raw JSON doesn't fit the markdown agent format; embed examples inline instead |
| CRM/prospect system | Business logic doesn't belong in an agent personality library |
| PDF report generator | Tool-specific feature, not an agent personality |
| Flask web app | Completely out of scope |
| Slash command routing (`/geo audit`) | Claude Code-specific; breaks 6 of 7 supported tools |
| Subagent orchestration files | Implementation detail, not personality definition |
| install.sh / uninstall.sh | agency-agents has its own installation system |

---

## File Inventory (4 new files)

```
marketing/marketing-geo-strategist.md        (~250-350 lines)
marketing/marketing-schema-architect.md      (~200-280 lines)
marketing/marketing-ai-content-optimizer.md  (~250-320 lines)
engineering/engineering-technical-seo.md     (~220-300 lines)
```

---

## Risk Assessment

| Risk | Likelihood | Mitigation |
|------|-----------|------------|
| Agents too long / information overload | Medium | Keep to proven agency-agents length patterns; be opinionated, not encyclopedic |
| Content becomes outdated (AI search evolves fast) | High | Include "freshness check" guidance in each agent; date-stamp key statistics |
| Overlap with existing marketing agents | Low | Existing agents cover social media, growth, and community — GEO is a new domain |
| Loss of automated tooling value | Medium | Reference geo-seo-claude for full tooling; agents capture the *knowledge*, not the *automation* |

---

## Summary

**Don't shove a tool system into a prompt library.** Instead, extract the substantial domain expertise from geo-seo-claude (GEO scoring, citability science, AI crawler management, platform-specific optimization, schema strategies) and package it into 4 well-crafted agent personalities that follow agency-agents' established format. Users get the knowledge immediately; those who want full automation are pointed to the original project.

This approach:
- Respects the architecture of both projects
- Works across all 7 supported tools (not just Claude Code)
- Adds zero dependencies
- Follows existing contribution guidelines
- Captures the most valuable asset: domain expertise
