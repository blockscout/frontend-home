# Slack summary

One message. Issue links are Slack-formatted links, `<url|text>`, so the bullet's title is the link and no
bare URL touches the next line. The recording link is the only bare URL, and a blank line follows it. A
placeholder is in angle brackets. `<название встречи>` is the meeting's "Name in the summary" in
[the table of meetings](SKILL.md#1-fetch-the-transcript). A block with nothing to list is dropped, heading
included.

```
Итоги <название встречи> <дата>
<ссылка на запись>

По задачам:
• <<ссылка на issue>|#<номер> <название>> — <решение в одну фразу>
• ...

Обновили описание:
• <<ссылка на issue>|#<номер> <название>>

Новые задачи:
• <<ссылка на issue>|<название>>

Action points:
• <@U…> — <что сделать>
```
