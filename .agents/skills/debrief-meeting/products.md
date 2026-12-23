# Products the meetings cover

Step 2 of `debrief-meeting` matches each topic to one row. One product per row. "Spoken as" is how the team
names the product in speech. The child is the directory in home's `children.txt` that holds the product's
code, or `—` when no child does.

| Product | Spoken as | Child |
| --- | --- | --- |
| Blockscout explorer, its UI | эксплорер | `frontend` |
| Blockscout backend: the core API, the indexer, and the microservices such as BENS, stats and metadata | бэкенд | — |
| Autoscout, its web app | автоскаут | `autoscout-frontend` |
| Autoscout, its backend: the deployer and billing | автоскаут | — |
| Admin panel | админка | — |
| Dev Portal, PRO API | developer portal | — |
| Tx Interpreter | интерпретатор, the transaction interpretation service | — |
| Landing | лендинг, the marketing site | — |
| Universal Bridge Indexer | Bridge Indexer, interchain indexer | — |
| App SDK | | `app-sdk` |

"Фронт" names the web app of whichever product the talk is about, so the word alone picks no row.

"Автоскаут" names the whole product, so the word alone picks no row either. What the topic is about decides:
a screen, a form or a control of the web app is the web app's row; the deployer, billing or the API is the
backend's row. A topic that gives no way to tell is kept for `autoscout-frontend`.

A product gets its child here when the child joins home. Whether that child is a target is not written
here: step 2 reads it from home's children list and the child's checkout.
