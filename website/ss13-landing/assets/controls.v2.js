const music = document.querySelector('#music');
const sound = document.querySelector('#sound');
const motion = document.querySelector('#motion');
const space = document.querySelector('.space');
const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');

function setMotion(paused) {
	space.classList.toggle('paused', paused);
	motion.title = paused ? 'Запустить движение звёзд' : 'Остановить движение звёзд';
	motion.setAttribute('aria-label', motion.title);
	motion.querySelector('.pause').style.display = paused ? 'none' : '';
	motion.querySelector('.resume').style.display = paused ? '' : 'none';
}

setMotion(reducedMotion.matches);
reducedMotion.addEventListener('change', event => setMotion(event.matches));
motion.addEventListener('click', () => setMotion(!space.classList.contains('paused')));
motion.hidden = false;

music.volume = 0.35;
music.addEventListener('playing', () => sound.setAttribute('aria-pressed', 'true'));
music.addEventListener('pause', () => sound.setAttribute('aria-pressed', 'false'));

async function playMusic() {
	sound.querySelector('span').textContent = 'Звук';
	try {
		await music.play();
	} catch (error) {
		if (error.name === 'NotAllowedError') {
			// Браузер разрешит воспроизведение после клика или касания.
			document.addEventListener('click', playMusic, { once: true });
		} else if (error.name !== 'AbortError') {
			sound.querySelector('span').textContent = 'Повторить';
		}
	}
}

sound.addEventListener('click', () => {
	document.removeEventListener('click', playMusic);
	if (music.paused) {
		playMusic();
	} else {
		music.pause();
	}
});
sound.hidden = false;
playMusic();
