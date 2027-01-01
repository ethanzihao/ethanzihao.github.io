# Zihao (Ethan) Tang

A Jekyll site for the root of ethanzihao.github.io. The production source starts with no posts or updates.

## Local development on macOS

Install Homebrew Ruby 4 with `brew install ruby` if needed. The helper also detects Homebrew's portable Ruby on Apple Silicon. Use Bundler 4, installed with `gem install bundler` under that Ruby if missing.

```sh
cd ~/dev/ethanzihao.github.io-v2
bash tools/site install
bash tools/site serve
```

Open http://127.0.0.1:4101/ for real content. Use a separate terminal for `bash tools/site preview` at http://127.0.0.1:4100/. This makes a disposable copy under .preview with 3,000 updates and 18 articles, including /explorations/example-0/. Restart it after edits. Stop either process with Control-C. To disable samples, use serve or build. Never edit or publish .preview. Production uses the root source, ignores dot directories and excludes tools. The preview generator refuses production mode.

## Structure and profile

- _config.yml holds the name, URL and collection defaults. Restart after changes.
- _data/profile.yml holds the role, institution, bio and contact links. The school URL is in index.html.
- Replace assets/images/profile.webp with a 4:5 portrait, ideally 600 × 750 pixels. Strip location metadata. Update the alt text in index.html if the subject changes.
- _layouts contains the HTML shell and article layout. _includes contains list items and resource links. Edit variables and typography in assets/site.css. The theme follows the system until toggled. Clear local storage for this origin to reset.
- _plugins/content.rb validates IDs and sorts yearly data. The two index.json templates produce searchable archives. assets/archive.js downloads one index on its corresponding archive page and inserts only the current page. An article remains readable without JS. Formulas then show as source.
- Add future sections as independent pages and link them in _layouts/default.html when ready.

## Update template

Add a list item to _data/updates/YYYY.yml. Replace the initial empty array when adding the first entry. Use a unique lowercase slug. Larger order appears first on the same day, then descending ID. Omit project or order if unnecessary. All updates, including future dates, are public on build.

```yaml
- id: replace-with-unique-id
  date: "2027-01-01"
  order: 1
  project: example
  text: |
    Replace with **one sentence** and an optional [link](/explorations/your-slug/).
```

Click the date to share /updates/#replace-with-unique-id. Combine filters and copy the resulting address.

## Exploration template

Create _explorations/your-slug.md. Keep the filename stable to preserve /explorations/your-slug/. Front matter is YAML between the two delimiter lines. Remove unused optional fields. Set published to true for release. For private drafts keep files outside Git. A public repository exposes committed drafts.

```markdown
---
title: "Replace this title"
date: 2027-01-01
updated: 2027-01-02
published: false
type: Note
tags: [C, HPC]
abstract: |
  Write a short, self-contained summary.
project: example
series: Example series
github:
pdf:
demo:
dataset:
---

## Question

Write here. Use $x^2$ inline.

$$
C_{ij} = \sum_{k=1}^{n} A_{ik}B_{kj}
$$

~~~c
int square(int x) { return x * x; }
~~~

<figure>
  <img src="/assets/images/example.webp" alt="Describe the result">
  <figcaption>Explain what to look for.</figcaption>
</figure>
```

Choose Project, Experiment, Note, Reading or Investigation independently of tags. Use updated for revisions and the same series value to group installments. Heading levels 2–4 populate the contents. See tools/example.md for tables, citations and footnotes. KaTeX and its license are in assets/math. Upload PDFs to assets/files and set pdf to /assets/files/filename.pdf. Use absolute HTTPS links for external resources. Embed trusted custom HTML or a script in Markdown, or point demo to a standalone page under assets. Only trusted authors should edit content.

## Projects

Add a mapping to _data/projects.yml, replacing the initial {}. Use the same project key in updates and articles. Article GitHub links override the project default. Related lists show at most five entries each and exclude the current article.

```yaml
example:
  name: Example
  github: https://github.com/OWNER/REPO
```

## Production and GitHub Pages

Run `bash tools/site build` and inspect _site. Stop the real-content server before building because it shares the output directory. Verify both archive indexes and feed.xml. Never commit generated output.

Deployment is pending owner approval. The recommended release keeps local main independent. After approval, inspect the existing remote branches, workflows and Pages settings, record the previous deployment and ensure academic-v2 is unused. Configure Pages to use GitHub Actions and permit academic-v2 in the github-pages environment. Prevent old workflows from redeploying the previous site. Add the existing repository as origin and push local main to the new academic-v2 branch with `git push -u origin main:academic-v2`. The workflow builds with the local plugin and publishes only _site. The old branch and commit history remain available. Old files remain accessible in Git history. Roll back by restoring the previous Pages source and redeploying it. See [GitHub Pages workflows](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).

After setup, review changes with git diff, stage the intended Markdown or YAML, commit, then run `git push origin main:academic-v2`. Check the Actions run and the live page.

## Troubleshooting

- If macOS selects Ruby 2.6, use the helper with Homebrew Ruby 4. Reinstall dependencies after changing Ruby.
- For native extension failures, check Xcode Command Line Tools and rerun install.
- For YAML errors, use spaces, quote titles containing punctuation, and check duplicate IDs. Keep update files as arrays.
- For missing articles, check published, date and filename. Restart after config or plugin edits.
- For a busy port, stop the previous server. If archive requests fail, serve over HTTP instead of opening a file URL.
