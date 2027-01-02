/* What the Fish! festival greetings
   ---------------------------------
   Only the greetings of today and tomorrow live here. Each evening (India time) the finished ones are taken out and
   tomorrow's is put in. With nothing to celebrate, this file ends with GREET([]).

   One greeting:
   { on: '2027-01-01',      the date, in the player's own calendar
     id: 'new-year-2027',   letters, digits, - and _
     title, line,           big text and small text, plain words, no emoji
     col: '#d9402b',        ribbon on the menu (white text on it)
     len: 10, say: .6,      seconds it lasts (5 to 14), and when the text appears
     draw(k) { ... } }      one frame

   k has: x (canvas 2d), w, h, t (seconds), dt, S (your own things between frames), still (true: no motion wanted), L (the player's look)
     k.sea({top,low,near,deep,stars,y})  sky and water in the game's style; k.sea.y is the horizon
     k.deck()                            wooden dock at the bottom; k.dock is its top edge
     k.fisher(X,Y,size,{back,look})      the player (feet at X,Y; about 80 high at size 1), or somebody else with look
     k.fish('Rohu',X,Y,length,{rot,flip}), k.cat('masala',X,Y,size), k.otter(X,Y,size,{joy:1,wave:1})  creatures, the five cats, the shopkeeper
     k.burst(X,Y,[colours],n,speed,{fish,g,z}) and k.bits()  sparks; fish:true makes them little fish. Call bits() once a frame
     k.once('name',seconds,()=>{...})    do something one time; k.ease(t,from,to) 0 to 1; k.pen() dot/line/shape; k.box; k.text
     k.tone([notes in Hz],seconds each), k.noise(seconds,Hz)   sounds; silent while the game is muted
   The text covers the top 30% of the screen, so keep the action below it. */
GREET([]);
