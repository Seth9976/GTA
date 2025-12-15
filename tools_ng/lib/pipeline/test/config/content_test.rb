require 'pipeline/config/projects'
require 'pipeline/config/contentparser'
#require 'pipeline/config/globals'
module Pipeline
module Test
  class Test1
    def initialize()
      Pipeline::Config.instance()
      proj = Pipeline::Project.new( "jimmy", "Jimmy", "x:/jimmy", Globals::instance().toolsroot + "/jimmy/bin/config.xml","jimmy" )
      proj.load_config()
     
      cp = ContentParser.new(proj)
      #out = cp.parse_xml("X:/pipedev/jimmy/bin/content/anim.xml")
      out = cp.parse_xml("X:/pipedev/jimmy/bin/content/peds.xml")
      
      
     out.pretty_print()

     
    end
  end
  
end
end

luke = Pipeline::Test::Test1.new()
