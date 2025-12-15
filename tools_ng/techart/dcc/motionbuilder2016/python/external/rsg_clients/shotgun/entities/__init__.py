"""
Automatically import all files in the same folder, allowing for seamless adding of new payloads
without having to update imports and setups
"""
import os
import glob

modules = glob.glob(os.path.dirname(__file__) + "/*.py")
__all__ = [os.path.basename(f)[:-3] for f in modules]
