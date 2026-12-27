# Game Off 2022
<h3>itch.io Link</h3>
<p>
You can play the game here: https://krasi0707.itch.io/the-adventures-of-the-heroic-fox
</p>
<h3>Description</h3>
<p>
Turn-based strategy game where you don't get to pick the actions you take but have to make do with what the hero provides you with. He can be quite stubborn so you only have a few suggestions to give him before his ego gets hurt which makes him more vulnerable to attacks. But if you leave his perfect plan untouched (as in encouraging it), his ego will get boosted which has its own benefits.
</p>
<h3>Screenshots</h3>
<div>
<img src="https://img.itch.zone/aW1hZ2UvMTgxNjkyOS8xMDk1NDIyNy5wbmc=/original/3uOitB.png" alt="Screenshot 1" width="320" height="180">
<img src="https://img.itch.zone/aW1hZ2UvMTgxNjkyOS8xMDY2NzgyOS5wbmc=/original/Fb8opq.png" alt="Screenshot 2" width="320" height="180">
<img src="https://img.itch.zone/aW1hZ2UvMTgxNjkyOS8xMDY2NzgzMy5wbmc=/original/toNF%2FM.png" alt="Screenshot 3" width="320" height="180">
<img src="https://img.itch.zone/aW1hZ2UvMTgxNjkyOS8xMDY2NzgzNS5wbmc=/original/1gbIzt.png" alt="Screenshot 4" width="320" height="180">
</div>
<h3>Credits</h3>
<ul>
<li><strong>Design, Programming & Writing</strong> - <a href="https://krasi0707.itch.io/">Krasimir Balchev</a> a.k.a. krasi0707</li>
<li><strong>Design & Art</strong> - <a href="https://www.youtube.com/channel/UC6AEAig50WUnBEk5hVkhHbg">poopie</a></li>
<li><strong>Music</strong> - <a href="https://www.instagram.com/doup_loa_plus/">Jaedan Calladine</a></li>
<li><strong>Sound Effects</strong> - <a href="https://freesound.org/people/n_audioman/sounds/325477/" target="_blank">ego down/whimper</a>, <a href="https://freesound.org/people/Planman/sounds/208111/" target="_blank">action poof</a>,&nbsp;<a href="https://www.instagram.com/noxsounddesign/" target="_blank">Damien Combe/Nox Sound Design</a> (everything else)</li>
</ul>

## Open Web Arcade build

This fork is the source of the hosted copy at https://openwebarcade.com/games/the-adventures-of-the-heroic-fox. The sprite imports use WebP quality 0.92 for this edition.

### Play on a phone

Tap **Begin journey**, then tap the game or **Continue** to advance a line. **Skip scene** moves directly to the next scene. In portrait, the bottom panel shows the enemy plan above the hero's moves. Tap two hero moves to swap them, then **Play turn** to fight. **Undo** reverses a swap, and **Pause** opens the speed control. In landscape you can tap the moves and the squire's speech bubble on the stage. Desktop mouse and keyboard controls still work.

### Export for the web

Use Godot 3.6.3 standard (non-Mono) with the matching non-threaded web export template. From the repository root, run

```sh
sh export-web.sh
```

Set `GODOT` to the executable path if it is not named `godot`. Serve `dist/game/` over HTTP or zip its contents with `index.html` at the root. Use the script for every release so the HTML5 preset's `touch.js` and `touch.css` files and the game credits accompany the engine files. An editor-only export omits the two browser files.

Original game by Krasimir Balchev (https://github.com/krasi070/Game-Off-2022), CC0.
