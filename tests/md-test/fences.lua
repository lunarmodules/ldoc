-- Run from the project root with lua tests/md-test/fences.lua
local markup = require 'ldoc.markup'
local doc = require 'ldoc.doc'
local render = markup.create({}, 'ldoc.markdown')
local file = doc.File('example.md')

-- Ignore highlighting spans, but check every character inside the outer fence.
local function unhighlight(html)
   return (html:gsub('<span class="[^"]+">', ''):gsub('</span>', ''))
end

local example = [[```python
def f():
    print("hello")
```
]]
local html = render('``````markdown\n'..example..'``````\n\nAfter.', file)
local text = unhighlight(html)
assert(text:match('^%s*<pre>\n(.-)</pre>%s*<p>After%.</p>%s*$') == example, html)

-- Only a bare, unindented fence can close the block. A longer one works.
html = render([[````c
int n;
````text
```` // comment
    ````
`````
```lua
local x
```]], file)
assert(html:find('<span class="keyword">int</span>', 1, true), html)
assert(unhighlight(html):find([[````text
```` // comment
    ````
</pre>]], 1, true), html)
assert(html:find('<pre>\n<span class="keyword">local</span> x\n</pre>', 1, true), html)

html = render('```\n<plain>\n```', file)
assert(html:match('<pre><code>%s*&lt;plain&gt;\n</code></pre>'), html)
