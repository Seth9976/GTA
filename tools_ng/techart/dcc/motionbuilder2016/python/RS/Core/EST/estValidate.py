'''
EST Validate Script

TODO:
Dpending on speed, we can run the bewlo process it speed up teh est export
1) Check if we have an EST meta file present
2) If not sync and then check again
3) if still not then run EST

'''

import RS.Core.EST.estEdit as edit
reload(edit)

'''
    Keyword Arguments:
    
        Passing True will disable our Logger shwoing up, this will instead show up after export as file is now located in the cutscene/process folder 
'''
edit.genShotTrack(True)

