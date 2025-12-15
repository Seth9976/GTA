clearlistener()
x = #(#(1,[4,5]),#(7,[2,9]),#(3,[0,7]))
	--x = #(1,67,34,23,5,7,34,2,43)
	
--print x	
fn compare v1 v2 =
(
	case of
	(
		(v1[1] < v2[1]): -1
		(v1[1] > v2[1]): 1
		--(v1 < v2):-1
		--(v1> v2):1
		default: 0
	)
)

fn compareid SearchKey CurrentElement =
(
	print "runnin"
	case of
	(
		(SearchKey < CurrentElement[1]):-1
		(SearchKey > CurrentElement[1]):1
		default:0
	)
)

fn LookupTableLookup itemKey itemTable = 
( 
--local lookupKey = #(itemKey) 
bsearch itemKey itemTable compareid 
)


qsort x compare

bsearch 1 x compareid

--print x
--for i in x do
--(
--	result =  (LookupTableLookup 1 i)
--	
--)



