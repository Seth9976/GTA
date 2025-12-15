clearlistener()
x = #(1,7,3,9,1)
b = #(5,3,5,1,2)
	--x = #(1,67,34,23,5,7,34,2,43)
	



indexArray = for i = 1 to x.count collect i


	
--print x	
fn compare v1 v2 valArray: =
(
	local c1 = valArray[v1]
	local c2 = valArray[v2]
	
	print c1
	print c2
	print "---------------"
		
	case of
	(
		(c1 < c2): -1
		(c1 > c2): 1
		default: 0
	)
	
)




qsort indexArray compare valArray:x

for i = 1 to x.count do print x[indexArray[i]]
for i = 1 to b.count do print b[indexArray[i]]


--bsearch 1 x compareid

--print x
--for i in x do
--(
--	result =  (LookupTableLookup 1 i)
--	
--)



