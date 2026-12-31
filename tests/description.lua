---
-- @module description
-- @summary Explicit summary and description tags.
-- @description These extend the text before the first tag, if there is any.

local description = {}

---
-- @description Only a description.
-- @return a table
function description.only_description ()
end

---
-- @summary A summary,
-- @summary in two parts.
-- @description A description
-- over two lines.
-- @description Another paragraph.
function description.both ()
end

--- Leading summary. Leading description.
-- @description More description.
-- @param x a value
function description.extended (x)
end

return description
