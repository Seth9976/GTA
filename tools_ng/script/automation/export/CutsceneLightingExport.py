__author__ = 'mharrison-ball'

from ctypes import *
from pyfbsdk import *
from pyfbsdk_additions import *

cdll.rexMBRage.CutsceneExporterInitialize_Py()

cdll.rexMBRage.ExportActiveCutscene_Py( False, True )
