---
name: tavily-search
description: |
  Use this skill whenever a task needs the web: searching for information, checking current facts or news, finding sources, reading a URL, finding a page on a site, or collecting many pages from a site. Use it for anything past your training data or anything the user wants verified online.
allowed-tools: Bash(npx @tavily/cli *)
---

# Tavily search

Run the Tavily CLI as `npx @tavily/cli <command>`; it is run on demand with npx, so there is no global
install and no need to check for it first.

The CLI spells parameters as flags (`--max-results`) with comma-separated lists
(`--include-domains sec.gov,reuters.com`). For exact parameters, run
`npx @tavily/cli <command> --help`, or see the
[API reference](https://docs.tavily.com/documentation/api-reference/endpoint/search).

| You have | You need | Use |
|---|---|---|
| A question or topic | Sources, facts or news | Search |
| URLs | Their content | Extract |
| A site, not the exact page | The right page's URL | [Map](#map) |
| A site section | Many of its pages | [Crawl](#crawl) |

## Search

**Use advanced search.** Set `--depth advanced` for every search unless the user needs a fast answer
to a simple lookup. It reaches more sources and ranks the passages that match your query.

**Write queries for a search engine.** Use the names and terms you expect on the page, not the user's whole
request. Split a question with several parts into one focused search per part. For a long written report,
search each part separately and extract the main sources for each before you write.

**Follow your leads.** When a result names a likely answer, test it right away: search that name with the
other details you know, or extract its page. Keep a lead that fits most details until a source contradicts it; a detail you can't confirm doesn't rule it out. When a search misses,
search the details again in their own words before adding names or filters you guessed, and build lists of
candidates from results, not memory. When a detail keeps coming back empty, work out what it refers to, such as
the role, event or term, and search for that.

`npx @tavily/cli search` prints each result's title, full URL and the first 600 characters of its matching
passages. Add `-o .tavily/<name>.json` to also save every result whole, so you can go back to it instead of
searching again. `--max-chars 0` prints the passages whole. Read a promising page in full with
`npx @tavily/cli extract <url>`.

**Batch independent searches.** Issue the searches for one step together in one turn, one Bash call each,
each holding a single `npx @tavily/cli` command. Bash calls run one after another but still use one turn.
Avoid `&`, `$(...)` and loops, which make the client ask for permission. Put the query in single quotes:
`npx @tavily/cli search 'Rust 2024 edition release date' --depth advanced --max-results 10 -o .tavily/rust-2024.json`.

**Work from saved files.** Keep results in `.tavily/` in the current folder and read them with `head`, `grep` or
`python3`. `-o` creates the folder and keeps it out of git, so don't create it yourself. For example, to find a name or number in a long page:

```bash
npx @tavily/cli extract 'https://example.com/report' -o .tavily/report.json
python3 -c 'import json,re; t=json.load(open(".tavily/report.json"))["results"][0]["raw_content"]; [print(t[max(0,m.start()-200):m.end()+200], "\n---") for m in re.finditer("2019", t)]'
```

**Ask for 10 results.** Set `--max-results 10`. **Narrow before you widen.** Filters help more than raising
`--max-results` further. Use `--time-range` or `--start-date`/`--end-date` for recent events or a stated
period. Use `--include-domains` when the answer lives on an official or named site; it is a hard filter, so
search again without it if it doesn't find the page.

**Keep large results on disk.** When a result is long, such as raw page content or a crawl, save it under
`.tavily/` and read only the parts you need.

**Read the results critically.** Count independent sources, not results. Treat a generated answer as a summary
to check, never as a source.

## Extract

Extract returns up to 20 URLs per call as markdown, including pages built with JavaScript.

- Extract only the few results worth reading. Snippets answer most facts.
- Extract full pages by default. Pass `--query` only to isolate one fact on a long page; if the passages come
  back cut off near what you need, extract again without it.
- Rerun with `--extract-depth advanced` when a page is built with JavaScript, the content is in a table, or
  the basic depth came back empty. Check `failed_results` every time and say which pages couldn't be read.

## Map

Map lists the URLs on a site without reading their content, so it is much faster than crawling. Use it when
you know which site holds the answer but not which page, or when you need to see how a site is organized
before you crawl it.

```bash
npx @tavily/cli map 'https://example.com/docs' --instructions 'API authentication' --limit 50 -o .tavily/map.json
```

### Find a page, then extract it

The most common use is a two-step lookup. Map the site with `--instructions` that describe what you're
looking for, such as "API authentication" or "pricing and plans", then extract the one or two URLs that
match. This costs much less than crawling the site to find a single page.

### Learn the structure before a crawl

When you need many pages from a site you don't know, map it first and read the paths. The URL patterns tell
you which section to crawl, for example `/docs/api/` instead of the whole domain, and they let you write
`--select-paths` patterns that match real URLs.

### Keep it bounded

Map starts one level deep from the URL you give it (`--max-depth 1`). Raise `--max-depth` only when the page
you need is buried, and keep a `--limit` on every call. If the site has a docs or blog subdomain, start the
map there instead of at the home page.

Full parameter list: https://docs.tavily.com/documentation/api-reference/endpoint/map

## Crawl

Crawl starts from a URL, follows links, and returns the content of each page it reaches. Use it when you need
many pages from one site, such as a whole docs section, a changelog archive, or pages that aren't linked
from the main navigation.

```bash
npx @tavily/cli crawl 'https://example.com/docs' --instructions 'API authentication' --max-depth 1 --limit 20 -o .tavily/crawl.json
```

### Always focus the crawl

An unfocused crawl returns every page it reaches and fills your context with content you won't use. Give
every crawl `--instructions` that describe the content you want. When the results go into your context, also
ask for chunks per page (`--chunks-per-source`) so each page comes back as its relevant parts instead of in
full.

### Start small

Each extra level of depth multiplies the number of pages and the time the crawl takes. Start at depth 1
(`--max-depth 1`) with a `--limit` of about 20 pages, look at what came back, and widen the crawl only if the
pages you need are missing. Always set a `--limit`, because without one a crawl can run much longer and cost
much more than expected.

### Aim it at the right section

When you know the section you need, restrict the crawl to it with `--select-paths`, such as `/docs/.*`,
instead of starting at the home page. When you don't know the site, map it first and build the path patterns
from the URLs you see.

### Reading pages or saving them

There are two reasons to crawl. When you need the content to answer a question, keep the crawl focused and
chunked as described above. When the user wants a copy of the site, such as docs to keep locally, they want
full pages saved as files: pass `--output-dir <dir>` to write each page as a `.md` file there, and `-o` to
also save the full JSON response.

### Check what failed

Look at `failed_results` after every crawl. Retry pages that failed with `--extract-depth advanced`, and tell
the user about any section the crawl couldn't read.

Full parameter list: https://docs.tavily.com/documentation/api-reference/endpoint/crawl

## When to stop

- Stop once two independent sources agree on a fact.
- Before you answer, close any gap your draft would mark unconfirmed or fill from memory: run one targeted
  search or reread the saved page.
- For releases, ownership, official figures and decisions by a named body, confirm on the official domain or
  repository. A secondary site or a generated answer is not enough.
