defmodule ElixirIpsum.Words do
  @moduledoc """
  The word list of each category.

  An entry can be a phrase, such as "no cap". Every list also needs plenty of single words,
  because `ElixirIpsum.Lorem` uses them to fill the last gap. The entries go into HTML as
  they are, so use only letters, digits, spaces, hyphens and apostrophes.
  """

  @classic ~w(
    lorem ipsum dolor sit amet consectetur adipiscing elit sed do eiusmod tempor
    incididunt ut labore et dolore magna aliqua enim ad minim veniam quis nostrud exercitation
    ullamco laboris nisi aliquip ex ea commodo consequat duis aute irure in reprehenderit
    voluptate velit esse cillum fugiat nulla pariatur excepteur sint occaecat cupidatat non
    proident sunt culpa qui officia deserunt mollit anim id est laborum curabitur pretium
    tincidunt lacus nunc pulvinar sapien ligula viverra mauris orci varius natoque penatibus
    magnis dis parturient montes nascetur ridiculus mus fusce fermentum odio nec arcu vivamus
    porta augue felis vitae suscipit massa tristique faucibus integer feugiat scelerisque
    eleifend donec pharetra vehicula ornare quam vulputate dignissim suspendisse potenti
  )

  @tech """
  API, SDK, CLI, JSON, YAML, DNS, CDN, GPU, SaaS, KPI, OAuth, GraphQL, WebSocket, DevOps,
  backend, frontend, serverless, microservices, monolith, middleware, container, cluster,
  sandbox, pipeline, webhook, payload, endpoint, latency, throughput, uptime, bandwidth,
  cache, queue, schema, migration, runtime, compiler, kernel, daemon, mutex, regex, token,
  checksum, hash, boolean, recursion, polymorphism, abstraction, dependency, framework,
  boilerplate, refactor, deploy, rollback, hotfix, changelog, backlog, sprint, standup,
  roadmap, stakeholder, synergy, scalable, async, stateless, idempotent, immutable,
  distributed, containerized, open-source, cloud-native, zero-downtime, mission-critical,
  technical debt, edge case, race condition, memory leak, merge conflict, pull request,
  code review, feature flag, load balancer, rate limit, null pointer, stack trace,
  infinite loop, legacy code, rubber duck, dark mode, tech stack, design system,
  source of truth, single point of failure, proof of concept, minimum viable product,
  machine learning, neural network, vector database, large language model, event loop,
  message broker, service mesh, unit test, flaky test, code freeze, release candidate,
  breaking change, happy path, root cause, out of memory, eventually consistent,
  blazingly fast, production ready, works on my machine, move fast, fail over, scale out,
  circle back, spin up, shift left, ship it, in the cloud, at the edge, under the hood,
  behind the firewall, off by one, turn it off and on again
  """

  @boomer """
  casserole, meatloaf, recliner, landline, rotary, answering machine, voicemail, fax, newspaper,
  coupons, clipboard, checkbook, stamps, envelope, thermostat, sprinklers, lawnmower, driveway,
  gutters, garage, toolbox, workbench, linoleum, wallpaper, doilies, potpourri, tupperware,
  jello, potluck, percolator, decaf, thermos, station wagon, carburetor, camper, cruise, golf,
  bowling, bridge, bingo, crossword, almanac, encyclopedia, typewriter, slideshow, camcorder,
  stereo, jukebox, sock hop, bell-bottoms, groovy, far out, right on, cardigan, slacks, loafers,
  suspenders, hankie, whippersnapper, shenanigans, hogwash, malarkey, balderdash,
  whatchamacallit, thingamajig, doohickey, pension, mortgage, handshake, elbow grease,
  bootstraps, retirement, grandkids, neighbors, back in my day, get off my lawn,
  kids these days, walked to school uphill both ways, in the snow, a firm handshake,
  who touched the thermostat, were you raised in a barn, money doesn't grow on trees,
  close the door, turn that music down, call your mother, print the email, reply all,
  forward this to ten friends, how do I open the PDF, the Google, the Facebook,
  is this thing on, speak to the manager, early bird special, all you can eat buffet,
  exact change, write a check, balance the checkbook, mow the lawn, wash the car on Sunday,
  the good china, the good scissors, plastic on the sofa, hard candy, butterscotch, prune juice,
  cottage cheese, a nickel for a soda, five cents, they don't make them like they used to,
  hold your horses, that's the ticket, fair and square, early to bed, sensible shoes,
  weather channel, road atlas, paper map, reading glasses
  """

  @gen_x """
  whatever, slacker, grunge, flannel, mixtape, cassette, walkman, boombox, VHS, MTV, Atari,
  arcade, pager, beeper, payphone, modem, floppy, dial-up, Usenet, zine, vinyl, skateboard,
  mosh, mullet, perm, hairspray, scrunchie, neon, spandex, denim, ripped jeans, combat boots,
  army jacket, corduroy, sarcasm, irony, apathy, cynical, angst, disaffected, unimpressed,
  unsupervised, latchkey, microwave, curfew, detention, homeroom, sitcom, rerun, matinee,
  multiplex, camcorder, Polaroid, synthesizer, breakdance, alternative, underground, sellout,
  poser, burnout, rad, gnarly, tubular, bodacious, radical, righteous, bogus, wicked, dude,
  psych, duh, barf, grody, chill, stoked, gag me with a spoon, as if, no duh, take a chill pill,
  talk to the hand, don't have a cow, eat my shorts, totally tubular, to the max,
  what's your damage, bite me, been there done that, never mind, not even mad, I'm fine,
  nobody asked me, latchkey kid, home before the streetlights, drank from the hose,
  raised by television, be kind rewind, late fees, video store, record store, coffee house,
  flannel shirt, garage band, college radio, liner notes, hidden track, guitar solo,
  power ballad, side ponytail, shoulder pads, leg warmers, jean jacket, high tops,
  parachute pants, trapper keeper, Saturday morning cartoons, TV dinner, frozen pizza,
  sugary cereal, after school special, prank call, busy signal, collect call,
  blow on the cartridge, middle child, forgotten generation, too cool to care, work to live,
  cubicle farm
  """

  @millennial """
  adulting, brunch, avocado, kombucha, kale, quinoa, sourdough, matcha, latte, cupcakes,
  bacon, hummus, sriracha, FOMO, YOLO, IRL, GIF, selfie, hashtag, blog, vlog, podcast,
  playlist, mixtape, iPod, dial-up, emoticon, meme, doggo, pupper, smol, heckin, awkward,
  amazeballs, totes, obvi, bae, squad, swag, epic, random, literally, seriously, stoked,
  hangry, humblebrag, clickbait, throwback, nostalgia, wanderlust, staycation, glamping,
  hygge, mindfulness, self-care, burnout, hustle, freelance, startup, coworking, minimalism,
  succulents, terrarium, macrame, chevron, flannel, beanie, mustache, fedora, chokers,
  leggings, vinyl, typewriter, polaroid, artisanal, handcrafted, vintage, upcycled,
  gluten-free, farm-to-table, small-batch, fixer-upper, avocado toast, pumpkin spice latte,
  cold brew, mason jar, food truck, overnight oats, skinny jeans, side part, ankle socks,
  ironic mustache, galaxy leggings, infinity scarf, statement necklace, student loans,
  side hustle, gig economy, open floor plan, shiplap wall, rose gold, millennial pink,
  edison bulbs, reclaimed wood, gallery wall, tiny house, plant parent, dog mom, fur baby,
  squad goals, treat yourself, winning at life, living my best life, I can't even,
  all the feels, on fleek, sorry not sorry, because reasons, nailed it, said no one ever,
  epic fail, for the win, keep calm, good vibes only, but first coffee, sunday scaries,
  bucket list, bullet journal, essential oils, adult coloring book, yoga pants, escape room,
  board game night, burned CD, away message, flip phone, boy band, 90s kid, low-rise jeans,
  frosted tips, butterfly clips, friendship bracelet
  """

  @gen_z """
  slay, bet, vibes, sus, mid, based, cringe, iconic, lowkey, highkey, bestie, bruh, fam, tea,
  drip, rizz, aura, lore, goated, bussin, cheugy, delulu, solulu, sigma, NPC, POV, FYP, oomf,
  moots, skibidi, yeet, yapping, cooked, cooking, ate, devoured, serving, vibing, ghosted,
  flexing, manifesting, unhinged, unserious, valid, extra, salty, pressed, shook, stan,
  ratio, ick, crashout, literally, honestly, basically, fr, ngl, tbh, icymi, chat, core,
  coded, girlypop, mewing, brainrot, bop, periodt, finna, no cap, big yikes,
  main character energy, side quest, rent free, touch grass, understood the assignment,
  it's giving, hits different, say less, let him cook, caught in 4K, living for this,
  soft launch, hard launch, glow up, vibe check, vibe shift, green flag, red flag,
  beige flag, plot twist, canon event, villain era, healing era, soft era, girl dinner,
  hot take, spill the tea, no thoughts just vibes, left no crumbs, I'm dead,
  we are so back, it's so over, real ones know, not the vibe, for the plot,
  do it for the bit, social battery, group chat, photo dump, iced coffee, thrift haul,
  fit check, bare minimum, locked in, big if true, the math is mathing, aura points,
  lost the plot, chronically online, okay but why, as you should
  """

  @gen_alpha """
  skibidi, rizz, rizzler, sigma, alpha, ohio, fanum, grimace, bruh, bro, chat, sus, cap, mewing,
  looksmaxxing, mogging, aura, brainrot, slop, slay, bussin, cringe, sweaty, noob, pog, poggers,
  GG, AFK, OP, NPC, GOAT, lag, glitch, spawn, respawn, grind, loot, skin, lobby, server, obby,
  Robux, Roblox, Minecraft, creeper, diamonds, crafting, mod, speedrun, boss, unboxing, slime,
  squishy, fidget, spinner, popit, plushie, blind box, stickers, iPad, tablet, YouTube, shorts,
  streamer, subscribe, emote, dab, floss, griddy, Stanley, skincare, serum, boba, takis,
  chicken nuggets, mac and cheese, juice box, screen time, what the sigma, only in ohio,
  fanum tax, plus one thousand aura, minus ten thousand aura, negative aura, infinite aura,
  erm what the sigma, erm actually, six seven, ice cream so good, bro thinks he's him,
  bro is cooked, let him cook, still water, those who know, crash out, lock in, winter arc,
  chat is this real, chat am I cooked, like and subscribe, smash that like button,
  just put the fries in the bag, my wifi is lagging, five more minutes, iPad kid,
  one more video, mom it's not a pause game, can't pause online, skip the ad, group chat drama,
  tung tung sahur, tralalero tralala, brr brr patapim, ballerina cappuccina, italian brainrot,
  sigma face, free skin, secret level, final boss, main character, glow up, ate that up, W rizz,
  L rizz, big W, massive L, no cap, on god
  """

  # Phrases contain spaces, so their lists are split at the commas instead.
  split = fn text -> text |> String.split(",") |> Enum.map(&String.trim/1) end

  # A tuple reaches any position instantly. A list has to be walked from the start.
  @entries %{
    classic: List.to_tuple(@classic),
    tech: List.to_tuple(split.(@tech)),
    boomer: List.to_tuple(split.(@boomer)),
    gen_x: List.to_tuple(split.(@gen_x)),
    millennial: List.to_tuple(split.(@millennial)),
    gen_z: List.to_tuple(split.(@gen_z)),
    gen_alpha: List.to_tuple(split.(@gen_alpha))
  }

  @type category :: :classic | :tech | :boomer | :gen_x | :millennial | :gen_z | :gen_alpha

  @doc """
  The words and phrases of a category, as a tuple.

      iex> ElixirIpsum.Words.entries(:classic) |> elem(0)
      "lorem"
  """
  @spec entries(category) :: tuple
  def entries(category), do: Map.fetch!(@entries, category)
end
