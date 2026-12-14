---
{{ title | yaml_property:"title" }}
{{ author | yaml_property:"author" }}
site: {{ site }}
source: {{ source }}
domain: {{ domain }}
language: {{ language }}
published: {{ published }}
word_count: {{ wordCount }}
---

![]({{ source }})

## Description

{# Wildberger's descriptions end in a block of links after a line of asterisks: keep only what comes before it (or before the first link), without trailing spaces. #}{{ description | replace:"/^(\*{3,}|[^\n]*https?\:\/\/)[\s\S]*$/m":"","/[ \t]+$/gm":"" | trim }}

## Transcript

{# defuddle's content is the embed, its truncated description, then the transcript: keep only the transcript. #}{% if content contains "## Transcript" %}{{ content | replace:"/^[\s\S]*?\n## Transcript\n+/":"" }}{% else %}_No transcript: the video has no captions on YouTube._{% endif %}
