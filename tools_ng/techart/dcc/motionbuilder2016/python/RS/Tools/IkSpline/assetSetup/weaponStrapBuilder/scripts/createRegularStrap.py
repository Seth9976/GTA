import inspect
import os
import uuid
import pyfbsdk as mobu
import json


from RS.Tools.IkSpline.assetSetup.weaponStrapBuilder.Rigging import Builder
reload(Builder)

def UpdateRig():
    strpUtils = Builder.StrapBuilder()
    strpUtils.createStrapRig()
