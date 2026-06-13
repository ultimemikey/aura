
require_relative "aura/aura"

router, server = Aura.new_app

router.draw do
  route "/" => "index"
 end

run server
