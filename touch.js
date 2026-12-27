// A phone layout for the free space around Godot's 16:9 stage.
// No synthetic mouse/key events. The game validates each request on its turn.
(() => {
	if (!navigator.maxTouchPoints && !matchMedia('(pointer: coarse)').matches) return;

	const panel = document.createElement('aside');
	panel.id = 'fox-touch';
	panel.setAttribute('aria-label', 'Touch controls');
	const top = document.createElement('header');
	const bottom = document.createElement('footer');
	panel.append(top, bottom);
	document.body.append(panel);
	let command = '';
	panel.addEventListener('click', event => {
		const button = event.target.closest('button');
		if (button && !button.disabled) command = button.dataset.press;
	});

	function add(parent, tag, text = '', style = '') {
		const el = document.createElement(tag);
		if (style) el.className = style;
		el.textContent = text;
		parent.append(el);
		return el;
	}

	function button(parent, id, label, disabled = false, style = '') {
		const b = add(parent, 'button', label, style);
		b.dataset.press = id;
		b.disabled = disabled;
		return b;
	}

	function moves(parent, list, player, state) {
		const count = state.columns;
		const row = add(parent, 'div', '', 'moves');
		row.style.gridTemplateColumns = 'repeat(' + count + ', minmax(0, 1fr))';
		list.forEach((item, i) => {
			const label = item.name === 'basic attack' ? 'Attack' : item.name === 'Empty Mind' ? 'Wait' : item.name;
			const move = player && state.view === 'plan' ? button(row, i, '', item.locked || !state.ready) : add(row, 'div');
			if (i === 0) move.style.gridColumnStart = count - list.length + 1;
			const icon = ['●', '▲', '■'][item.shape];
			add(move, 'b', item.locked ? 'Lock' : icon + (item.double ? ' ×2' : ''), 'shape-' + item.shape);
			add(move, 'span', label);
			if (player && state.view === 'plan') {
				move.setAttribute('aria-label', 'Move ' + (i + 1) + ', ' + item.name);
				move.setAttribute('aria-pressed', String(item.selected));
			}
		});
	}

	function render(json) {
		const state = JSON.parse(json);
		panel.dataset.view = state.view;
		top.replaceChildren();
		bottom.replaceChildren();
		const heading = add(top, 'div', '', 'heading');
		if (state.pause) button(heading, 'pause', 'Pause');
		const tools = add(bottom, 'div', '', 'tools');
		switch (state.view) {
			case 'menu':
				add(top, 'small', 'The adventures of the');
				add(top, 'h1', 'Heroic Fox');
				add(bottom, 'p', 'The hero picks the moves. You decide when to swap them.');
				button(tools, 'settings', 'Options');
				button(tools, 'start', 'Begin journey', false, 'main');
				break;
			case 'dialogue':
				add(heading, 'strong', state.title);
				add(top, 'p', state.text);
				button(tools, 'skip', 'Skip scene');
				button(tools, 'next', 'Continue', false, 'main');
				break;
			case 'settings':
				add(top, 'strong', state.title);
				const speed = add(top, 'div', '', 'speed');
				button(speed, 'slower', '−', state.speed <= 0.5);
				add(speed, 'span', 'Battle speed  ' + state.speed + '×');
				button(speed, 'faster', '+', state.speed >= 10);
				if (state.tutorial) button(tools, 'tutorial', 'Tutorial ' + (state.on ? 'on' : 'off'));
				if (state.menu) button(tools, 'title', 'Title screen');
				if (state.retry) button(tools, 'retry', 'Retry', false, 'main');
				else button(tools, 'resume', state.menu ? 'Resume' : 'Close', false, 'main');
				break;
			case 'choice':
				add(top, 'strong', 'Teach the hero');
				state.choices.forEach(([label, info], index) => {
					const choice = button(tools, index, label);
					add(choice, 'span', info);
				});
				break;
			case 'plan':
			case 'battle':
				add(heading, 'strong', state.view === 'plan' ? 'Plan your turn' : 'In battle');
				add(top, 'p', 'Hero  ' + state.hero + ' HP   ·   Ego  ' + state.ego);
				add(top, 'p', state.enemy + '  ' + state.health + ' HP');
				if (state.view === 'plan') add(top, 'small', 'Tap two hero moves to swap them');
				if (state.moves && (state.moves.length || state.foes.length)) {
					const board = add(bottom, 'div', '', 'board');
					add(board, 'small', state.enemy);
					moves(board, state.foes, false, state);
					add(board, 'small', 'Hero');
					moves(board, state.moves, true, state);
				}
				if (state.view === 'plan') {
					if (state.reroll) button(tools, 'reroll', 'New plan', !state.ready);
					button(tools, 'undo', 'Undo', !state.undo || !state.ready);
					button(tools, 'fight', 'Play turn', !state.ready, 'main');
				}
				break;
		}
	}

	window.FoxTouch = {
		render,
		take() {
			const next = command;
			command = '';
			return next;
		},
	};
})();
