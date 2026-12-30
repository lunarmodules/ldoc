--- A parcel.
-- @classmod Parcel
local Parcel = {}

--- Create a parcel.
-- @param destination A city name.
function Parcel.new(destination)
   return {destination = destination}
end

--- Pack items.
-- @param ... Items to pack.
function Parcel.pack(...)
   return {...}
end

--- Read the destination set by @{Parcel.new}.
-- @see parcel:new
function Parcel:city()
   return self.destination
end

return Parcel
