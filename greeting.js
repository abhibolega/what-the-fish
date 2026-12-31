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
GREET([{
  on: '2027-01-01', id: 'new-year-2027', title: 'Happy New Year!', line: 'Fresh water, fresh luck. Cast off!', col: '#b3261e', len: 11, say: .8,
  draw(k) {
    const { x, w, h, t } = k, c = [['#ffd23f', '#fff3b0'], ['#ff7d9c', '#ffd9e6'], ['#6fe0e6', '#ffffff'], ['#ffab1f', '#ff6a3d'], ['#9be37a', '#eaffd9']];
    k.sea({ top: '#081c3e', low: '#2b5f94', near: '#1d6c93', deep: '#08334f', stars: true, y: .58 });
    const sea = k.sea.y, X = w * .5, Y = h * .43;
    // fish leap out of the water and go off like rockets
    [[1.0, .2, .36, 0], [1.9, .8, .39, 1], [2.9, .34, .33, 2], [4.6, .72, .35, 3], [5.4, .22, .4, 4], [6.3, .84, .34, 0], [7.1, .4, .36, 1], [7.9, .66, .38, 2], [8.7, .26, .35, 3]].forEach(([at, u, v, n], i) => {
      const p = (t - at) / .8;
      if (p > 0 && p < 1 && !k.still) { const y = k.lerp(sea + 30, h * v, 1 - (1 - p) * (1 - p)); x.strokeStyle = c[n][0] + '88'; x.lineWidth = 3; x.beginPath(); x.moveTo(w * u, Math.min(sea + 20, y + 80)); x.lineTo(w * u, y + 14); x.stroke(); k.fish(['Rohu', 'Goldfish', 'Tuna'][i % 3], w * u, y, 40, { rot: -1.5 }); }
      k.once('up' + i, at, () => k.noise(.3, 1400));
      k.once('go' + i, at + .8, () => { k.burst(w * u, h * v, c[n], 30, 165, { fish: true, z: 3.2 }); k.noise(.4, 380); });
    });
    k.bits();
    // the old year goes down, the new one comes up on the hook
    const down = k.ease(t, .2, 1.6), up = k.ease(t, 2.2, 3.8), bob = Math.sin(t * 2) * 4, z = Math.min(w * .27, 130);
    x.save(); x.beginPath(); x.rect(0, 0, w, sea + 26); x.clip();
    if (down < 1) { x.globalAlpha = 1 - down * .6; k.text('2026', X, sea - 14 + down * 130, z * .7, '#8fb4c9', 9); x.globalAlpha = 1; }
    if (up > 0) { const y = k.lerp(sea + 130, h * .47, up) + bob; k.text('2027', X, y, z, '#ffd23f', 14); x.strokeStyle = '#fff8e6'; x.lineWidth = 2; x.beginPath(); x.moveTo(X, y - z * .42); x.lineTo(X, y - z * .62); x.stroke(); }
    x.restore();
    const p = k.pen(), ty = up > 0 ? k.lerp(sea + 130, h * .47, up) + bob - z * .62 : sea + 6, fx = w * .5, fy = h * .86 + 34, s = Math.min(1.5, h / 640), rx = fx + 12 * s, ry = fy - 136 * s;
    k.once('in', 2.3, () => { k.burst(X, sea + 8, ['#ffffff', '#bfeef5'], 22, 120, { g: 260 }); k.noise(.35, 700); });
    k.once('yes', 3.9, () => { k.burst(X, h * .47, ['#ffd23f', '#ffffff'], 40, 210); k.tone([523, 659, 784, 1047], .13); });
    k.deck();
    x.strokeStyle = '#fff8e6cc'; x.lineWidth = 1.6; x.beginPath(); x.moveTo(rx, ry); x.quadraticCurveTo(k.lerp(rx, X, .5) + 26, (ry + ty) / 2, X, ty); x.stroke();
    k.otter(w * .84, h * .86 + 40, s * .8, { joy: t > 3.9 ? 1 : 0, wave: 1 });
    k.cat('masala', w * .17, h * .86 + 38, s * .85);
    k.fisher(fx, fy, s, { back: 1 });
    p.dot('#ffd23f', X, ty, 3);
  }
}]);
