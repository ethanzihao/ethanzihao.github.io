require "fileutils"
require "date"
require "yaml"
include FileUtils
abort "Local preview only" if ENV["JEKYLL_ENV"] == "production"
Dir.chdir File.expand_path("..", __dir__)
dest = File.expand_path(".preview")
mkdir_p dest
cp_r %w[_config.yml _layouts _includes _plugins _data assets updates explorations index.html 404.html feed.xml], dest
mkdir_p "#{dest}/_explorations"
Dir.chdir(dest) do
  File.open("_config.yml","a"){ |f| f.puts "sample: true" }
  titles = ["Loop ordering and cache locality in matrix multiplication", "Lexical scope in a small Scheme interpreter", "A visual introduction to spanning trees", "Reading notes on the memory hierarchy", "When does parallelism stop helping?", "Representing a matrix in C"]
  projects = %w[matrix-computing scheme graphs systems parallelism matrix-computing]
  abstracts = [
    "A comparison of two ways to traverse a row-major matrix, with a worked example of the addresses touched by each inner loop.",
    "A small example shows why a procedure needs to remember the environment in which it was defined.",
    "Removing edges from cycles gives a constructive way to find a spanning tree.",
    "How blocks move between levels of memory, and why the order of reads matters.",
    "A question about how the cost of synchronization changes with the number of workers.",
    "A flat array can represent a rectangular grid. What changes when the stride exceeds the row length?"
  ]
  today = Date.today
  rows = Array.new(3000) do |i|
    k = i%6
    {"id"=>"sample-#{i}", "date"=>(today-i*3/2).iso8601, "project"=>projects[k],
     "text"=>["Compare the **ijk** and **ikj** loops in the [matrix example](/explorations/example-0/).","Trace a closure through two nested environments in Scheme.","Draw a spanning tree by removing one edge from each cycle.","Review the difference between spatial and temporal locality.","Estimate the cost of a barrier across worker threads.","Check row offsets in a rectangular array."][k]}
  end
  rows.group_by{|r| r["date"][0,4]}.each{|year,data| File.write("_data/updates/#{year}.yml",data.to_yaml)}
  18.times do |i|
    k = i%6
    data = {"title"=>titles[k]+(i<6 ? "" : " · Example #{i}"),"date"=>(today-i*29).iso8601,
      "type"=>%w[Experiment Project Note Reading Investigation Note][k],"abstract"=>abstracts[k],
      "project"=>projects[k],"tags"=>[projects[k],k==0 ? "C" : "Notes"]}
    if i==0
      data.merge!("updated"=>today.iso8601,"github"=>"https://github.com/ethanzihao")
    end
    body = i==0 ? File.read("../tools/example.md") : "## Example\n\n#{abstracts[k]}\n\nThis entry is for layout testing only."
    File.write("_explorations/example-#{i}.md",data.to_yaml+"---\n"+body)
  end
end
Dir.chdir(dest)
exec "bundle","exec","jekyll","serve","--source",dest,"--destination","#{dest}/_site","--no-watch","--port","4100"
