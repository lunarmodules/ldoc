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

-- Unlabelled fences must not acquire indentation or merge across blank lines.
local plain = 'def f():\n    pass\n'
html = render('````\n'..plain..'````\n\n``````\n'..example..'``````', file)
local blocks = {}
for body in html:gmatch('<pre><code>(.-)</code></pre>') do
   blocks[#blocks+1] = body
end
assert(#blocks == 2 and blocks[1] == plain and blocks[2] == example, html)

html = render('```\n<plain> & </code></pre>\n```', file)
assert(html:match('^%s*<pre><code>&lt;plain&gt; &amp; &lt;/code&gt;&lt;/pre&gt;\n</code></pre>%s*$'), html)

-- Raw HTML can protect an already protected fence. Restore only generated keys.
local before = '<div>Before</div>\n\n'
local after = '\n\n<div>\nAfter\n</div>'
local function check_mixed(fence, body)
   local result = render(before..fence..'\n'..body..fence..after, file)
   local expected = before..'<pre><code>'..body..'</code></pre>'..after
   assert(result:find(expected, 1, true), result)
end

check_mixed('```', 'x\n')
check_mixed('``````', example)
check_mixed('````', 'HASH018X HASH118X %1 %%\n')
