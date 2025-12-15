from pyfbsdk import *
import time

import RS.Config
import RS.Globals



class Job:
    def __init__( self, filename, ID ):
        self._ID = ID
        self._fbxFilePath = filename
        
        
        
    def Start(self):
        print "processing file {0}".format(self._fbxFilePath);
        openOptions = FBFbxOptions(True)
        
        
        FBApplication().FileOpen( self._fbxFilePath, False, openOptions )
        
        
    
    
        
