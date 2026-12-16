#!/bin/sh
# Renders the six flyers. Run from this folder.
for v in surprise search friends; do
  node ../../launch/src/shot.mjs still flyers.html ../tuulit-flyer-$v-4x5.png 1080 1350 "v=$v"
  node ../../launch/src/shot.mjs still flyers.html ../tuulit-flyer-$v-story.png 1080 1920 "v=$v&f=story"
done
