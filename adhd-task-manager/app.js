// ============================================
// FocusFlow - ADHD-Friendly Task Manager
// ============================================

(function () {
  'use strict';

  // ---- State ----
  const STATE_KEY = 'focusflow_tasks';
  const PREFS_KEY = 'focusflow_prefs';

  let tasks = loadTasks();
  let prefs = loadPrefs();
  let currentView = 'focus';
  let currentEnergy = prefs.energy || 'all';
  let timerInterval = null;
  let timerSeconds = 0;
  let timerRunning = false;

  // ---- DOM refs ----
  const $ = (id) => document.getElementById(id);

  const views = {
    focus: $('view-focus'),
    list: $('view-list'),
    dump: $('view-dump'),
    done: $('view-done'),
  };

  // ---- Persistence ----
  function loadTasks() {
    try {
      return JSON.parse(localStorage.getItem(STATE_KEY)) || [];
    } catch {
      return [];
    }
  }

  function saveTasks() {
    localStorage.setItem(STATE_KEY, JSON.stringify(tasks));
  }

  function loadPrefs() {
    try {
      return JSON.parse(localStorage.getItem(PREFS_KEY)) || {};
    } catch {
      return {};
    }
  }

  function savePrefs() {
    localStorage.setItem(PREFS_KEY, JSON.stringify(prefs));
  }

  // ---- Task helpers ----
  function createTask(title, energy, time) {
    return {
      id: Date.now().toString(36) + Math.random().toString(36).slice(2, 6),
      title: title.trim(),
      energy: energy || 'medium',
      time: parseInt(time) || 15,
      subtasks: [],
      completed: false,
      completedAt: null,
      createdAt: new Date().toISOString(),
    };
  }

  function todayStr() {
    return new Date().toISOString().slice(0, 10);
  }

  function getTodayCompleted() {
    const today = todayStr();
    return tasks.filter(
      (t) => t.completed && t.completedAt && t.completedAt.slice(0, 10) === today
    );
  }

  function getPendingTasks() {
    return tasks.filter((t) => !t.completed);
  }

  function getFilteredPending() {
    const pending = getPendingTasks();
    if (currentEnergy === 'all') return pending;
    return pending.filter((t) => t.energy === currentEnergy);
  }

  function completeTask(id) {
    const task = tasks.find((t) => t.id === id);
    if (task) {
      task.completed = true;
      task.completedAt = new Date().toISOString();
      saveTasks();
      updateStreak();
      triggerReward();
    }
  }

  function deleteTask(id) {
    tasks = tasks.filter((t) => t.id !== id);
    saveTasks();
  }

  // ---- Streak ----
  function updateStreak() {
    const completed = getTodayCompleted().length;
    prefs.streak = completed;
    prefs.lastActiveDate = todayStr();
    savePrefs();
    $('streak-count').textContent = completed;
  }

  // ---- Dark Mode ----
  function initDarkMode() {
    if (prefs.darkMode) {
      document.body.classList.add('dark');
      $('mode-icon').innerHTML = '&#9728;';
    }
  }

  $('mode-toggle').addEventListener('click', () => {
    document.body.classList.toggle('dark');
    prefs.darkMode = document.body.classList.contains('dark');
    $('mode-icon').innerHTML = prefs.darkMode ? '&#9728;' : '&#9790;';
    savePrefs();
  });

  // ---- Energy Buttons ----
  document.querySelectorAll('.energy-btn').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('.energy-btn').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      currentEnergy = btn.dataset.energy;
      prefs.energy = currentEnergy;
      savePrefs();
      renderCurrentView();
    });
  });

  function setActiveEnergy() {
    document.querySelectorAll('.energy-btn').forEach((b) => {
      b.classList.toggle('active', b.dataset.energy === currentEnergy);
    });
  }

  // ---- View Tabs ----
  document.querySelectorAll('.tab').forEach((tab) => {
    tab.addEventListener('click', () => {
      switchView(tab.dataset.view);
    });
  });

  function switchView(view) {
    currentView = view;
    document.querySelectorAll('.tab').forEach((t) => {
      t.classList.toggle('active', t.dataset.view === view);
    });
    Object.keys(views).forEach((v) => {
      views[v].classList.toggle('hidden', v !== view);
    });
    renderCurrentView();
  }

  function renderCurrentView() {
    switch (currentView) {
      case 'focus':
        renderFocus();
        break;
      case 'list':
        renderList();
        break;
      case 'dump':
        renderDump();
        break;
      case 'done':
        renderDone();
        break;
    }
    renderProgress();
  }

  // ---- Focus Mode ----
  function renderFocus() {
    const filtered = getFilteredPending();
    const card = $('focus-card');
    const empty = $('focus-empty');

    if (filtered.length === 0) {
      card.style.display = 'none';
      empty.style.display = 'block';
      return;
    }

    empty.style.display = 'none';
    card.style.display = 'block';

    const task = filtered[0];
    $('focus-title').textContent = task.title;

    const energyTag = $('focus-energy-tag');
    energyTag.textContent = task.energy + ' energy';
    energyTag.className = 'focus-energy-tag ' + task.energy;

    $('focus-time').textContent = task.time + ' min estimate';
    card.dataset.taskId = task.id;

    // Render subtasks
    const subtaskContainer = $('focus-subtasks');
    subtaskContainer.innerHTML = '';
    if (task.subtasks && task.subtasks.length > 0) {
      task.subtasks.forEach((st, i) => {
        const div = document.createElement('div');
        div.className = 'focus-subtask-item' + (st.done ? ' completed' : '');
        const cb = document.createElement('input');
        cb.type = 'checkbox';
        cb.checked = st.done;
        cb.addEventListener('change', () => {
          task.subtasks[i].done = cb.checked;
          saveTasks();
          renderFocus();
        });
        const label = document.createElement('span');
        label.textContent = st.text;
        div.appendChild(cb);
        div.appendChild(label);
        subtaskContainer.appendChild(div);
      });
    }

    // Timer
    const timerSection = $('focus-timer');
    timerSection.style.display = 'block';
    timerSeconds = task.time * 60;
    updateTimerDisplay();
  }

  // Focus actions
  $('focus-complete').addEventListener('click', () => {
    const id = $('focus-card').dataset.taskId;
    if (id) {
      completeTask(id);
      stopTimer();
      renderCurrentView();
    }
  });

  $('focus-skip').addEventListener('click', () => {
    const filtered = getFilteredPending();
    if (filtered.length > 1) {
      // Move first task to end
      const task = filtered[0];
      const idx = tasks.indexOf(task);
      tasks.splice(idx, 1);
      tasks.push(task);
      saveTasks();
      stopTimer();
      renderFocus();
    }
  });

  // ---- Break Down ----
  $('focus-break-down').addEventListener('click', () => {
    const id = $('focus-card').dataset.taskId;
    const task = tasks.find((t) => t.id === id);
    if (!task) return;

    $('breakdown-task-name').textContent = task.title;
    $('breakdown-modal').style.display = 'flex';

    const inputs = $('breakdown-inputs');
    inputs.innerHTML = '';
    for (let i = 0; i < 3; i++) {
      const inp = document.createElement('input');
      inp.type = 'text';
      inp.className = 'breakdown-step';
      inp.placeholder = 'Step ' + (i + 1) + '...';
      inp.autocomplete = 'off';
      inputs.appendChild(inp);
    }
    inputs.querySelector('input').focus();
  });

  $('breakdown-add-step').addEventListener('click', () => {
    const inputs = $('breakdown-inputs');
    const count = inputs.querySelectorAll('input').length;
    const inp = document.createElement('input');
    inp.type = 'text';
    inp.className = 'breakdown-step';
    inp.placeholder = 'Step ' + (count + 1) + '...';
    inp.autocomplete = 'off';
    inputs.appendChild(inp);
    inp.focus();
  });

  $('breakdown-save').addEventListener('click', () => {
    const id = $('focus-card').dataset.taskId;
    const task = tasks.find((t) => t.id === id);
    if (!task) return;

    const inputs = $('breakdown-inputs').querySelectorAll('input');
    const steps = [];
    inputs.forEach((inp) => {
      const val = inp.value.trim();
      if (val) steps.push({ text: val, done: false });
    });

    if (steps.length > 0) {
      task.subtasks = steps;
      saveTasks();
    }

    $('breakdown-modal').style.display = 'none';
    renderFocus();
  });

  $('breakdown-cancel').addEventListener('click', () => {
    $('breakdown-modal').style.display = 'none';
  });

  $('breakdown-modal').addEventListener('click', (e) => {
    if (e.target === $('breakdown-modal')) {
      $('breakdown-modal').style.display = 'none';
    }
  });

  // ---- Timer ----
  function updateTimerDisplay() {
    const mins = Math.floor(timerSeconds / 60);
    const secs = timerSeconds % 60;
    $('timer-display').textContent =
      String(mins).padStart(2, '0') + ':' + String(secs).padStart(2, '0');
  }

  function stopTimer() {
    clearInterval(timerInterval);
    timerInterval = null;
    timerRunning = false;
    $('timer-start').textContent = 'Start Timer';
    $('timer-reset').style.display = 'none';
  }

  $('timer-start').addEventListener('click', () => {
    if (timerRunning) {
      // Pause
      clearInterval(timerInterval);
      timerRunning = false;
      $('timer-start').textContent = 'Resume';
    } else {
      // Start/resume
      timerRunning = true;
      $('timer-start').textContent = 'Pause';
      $('timer-reset').style.display = 'inline-block';
      timerInterval = setInterval(() => {
        timerSeconds--;
        if (timerSeconds <= 0) {
          timerSeconds = 0;
          stopTimer();
          $('timer-display').textContent = "Time's up!";
        }
        updateTimerDisplay();
      }, 1000);
    }
  });

  $('timer-reset').addEventListener('click', () => {
    stopTimer();
    const id = $('focus-card').dataset.taskId;
    const task = tasks.find((t) => t.id === id);
    if (task) {
      timerSeconds = task.time * 60;
      updateTimerDisplay();
    }
  });

  // ---- Progress Bar ----
  function renderProgress() {
    const total = tasks.length;
    const done = getTodayCompleted().length;
    const pending = getPendingTasks().length;
    const allRelevant = done + pending;

    const pct = allRelevant > 0 ? (done / allRelevant) * 100 : 0;
    $('progress-fill').style.width = pct + '%';
    $('progress-text').textContent = done + ' of ' + allRelevant + ' done today';
  }

  // ---- List View ----
  function renderList() {
    const list = $('task-list');
    const emptyMsg = $('list-empty');
    const filtered = getFilteredPending();

    list.innerHTML = '';

    if (filtered.length === 0) {
      emptyMsg.style.display = 'block';
      return;
    }

    emptyMsg.style.display = 'none';

    filtered.forEach((task) => {
      const li = document.createElement('li');
      li.className = 'task-item';

      const cb = document.createElement('input');
      cb.type = 'checkbox';
      cb.addEventListener('change', () => {
        completeTask(task.id);
        renderCurrentView();
      });

      const content = document.createElement('div');
      content.className = 'task-item-content';

      const title = document.createElement('div');
      title.className = 'task-item-title';
      title.textContent = task.title;

      const meta = document.createElement('div');
      meta.className = 'task-item-meta';

      const energyTag = document.createElement('span');
      energyTag.className = 'task-tag ' + task.energy;
      energyTag.textContent = task.energy;

      const timeTag = document.createElement('span');
      timeTag.className = 'task-tag time';
      timeTag.textContent = task.time + ' min';

      if (task.subtasks && task.subtasks.length > 0) {
        const doneCount = task.subtasks.filter((s) => s.done).length;
        const stepsTag = document.createElement('span');
        stepsTag.className = 'task-tag time';
        stepsTag.textContent = doneCount + '/' + task.subtasks.length + ' steps';
        meta.appendChild(stepsTag);
      }

      meta.appendChild(energyTag);
      meta.appendChild(timeTag);
      content.appendChild(title);
      content.appendChild(meta);

      const del = document.createElement('button');
      del.className = 'task-delete';
      del.innerHTML = '&times;';
      del.title = 'Delete task';
      del.addEventListener('click', (e) => {
        e.stopPropagation();
        deleteTask(task.id);
        renderCurrentView();
      });

      li.appendChild(cb);
      li.appendChild(content);
      li.appendChild(del);
      list.appendChild(li);
    });
  }

  // Add task from list view
  function addTaskFromList() {
    const input = $('list-task-input');
    const title = input.value.trim();
    if (!title) return;

    const energy = $('list-energy-select').value;
    const time = $('list-time-select').value;

    tasks.unshift(createTask(title, energy, time));
    saveTasks();
    input.value = '';
    input.focus();
    renderCurrentView();
  }

  $('list-add-btn').addEventListener('click', addTaskFromList);
  $('list-task-input').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') addTaskFromList();
  });

  // ---- Brain Dump ----
  let dumpSessionCount = 0;

  function renderDump() {
    $('dump-input').focus();
    $('dump-count').textContent =
      dumpSessionCount > 0
        ? dumpSessionCount + ' tasks captured this session!'
        : '';
  }

  $('dump-input').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') {
      const input = $('dump-input');
      const title = input.value.trim();
      if (!title) return;

      // Add as medium energy, 15 min default
      tasks.unshift(createTask(title, 'medium', 15));
      saveTasks();
      dumpSessionCount++;

      // Show in recent list
      const recentContainer = $('dump-recent');
      recentContainer.classList.add('has-items');
      const recentList = $('dump-recent-list');
      const li = document.createElement('li');
      li.textContent = title;
      recentList.insertBefore(li, recentList.firstChild);

      // Keep only last 10
      while (recentList.children.length > 10) {
        recentList.removeChild(recentList.lastChild);
      }

      input.value = '';
      $('dump-count').textContent = dumpSessionCount + ' tasks captured this session!';
      renderProgress();
    }
  });

  // ---- Done Today View ----
  const encouragements = [
    "You're doing amazing!",
    'Every task counts. Keep going!',
    'Look at you being productive!',
    "Progress, not perfection. You're crushing it!",
    'Your brain is awesome. Give it a high five!',
    "Small steps add up. You're proof!",
    "You showed up today. That's already a win!",
    "Your future self is thanking you right now!",
    'Consistency beats intensity. Nice work!',
    "You're building momentum!",
  ];

  function renderDone() {
    const completed = getTodayCompleted();
    const list = $('done-list');
    const empty = $('done-empty');

    $('done-count-big').textContent = completed.length;

    if (completed.length === 0) {
      empty.style.display = 'block';
      list.innerHTML = '';
      $('done-encouragement').textContent = '';
      return;
    }

    empty.style.display = 'none';
    $('done-encouragement').textContent =
      encouragements[completed.length % encouragements.length];

    list.innerHTML = '';
    completed
      .sort((a, b) => (b.completedAt || '').localeCompare(a.completedAt || ''))
      .forEach((task) => {
        const li = document.createElement('li');
        li.textContent = task.title;
        list.appendChild(li);
      });
  }

  // ---- Confetti / Rewards ----
  const canvas = $('confetti-canvas');
  const ctx = canvas.getContext('2d');
  let confettiPieces = [];
  let confettiAnimating = false;

  function resizeCanvas() {
    canvas.width = window.innerWidth;
    canvas.height = window.innerHeight;
  }
  window.addEventListener('resize', resizeCanvas);
  resizeCanvas();

  function triggerReward() {
    // Launch confetti
    const colors = ['#6c63ff', '#4caf82', '#f5a623', '#e57373', '#81c784', '#ffb74d', '#8b84ff'];
    confettiPieces = [];

    for (let i = 0; i < 80; i++) {
      confettiPieces.push({
        x: Math.random() * canvas.width,
        y: -20 - Math.random() * 100,
        w: 6 + Math.random() * 6,
        h: 4 + Math.random() * 4,
        color: colors[Math.floor(Math.random() * colors.length)],
        vx: (Math.random() - 0.5) * 6,
        vy: 2 + Math.random() * 4,
        rotation: Math.random() * 360,
        rotSpeed: (Math.random() - 0.5) * 10,
        opacity: 1,
      });
    }

    if (!confettiAnimating) {
      confettiAnimating = true;
      animateConfetti();
    }
  }

  function animateConfetti() {
    ctx.clearRect(0, 0, canvas.width, canvas.height);

    confettiPieces = confettiPieces.filter((p) => p.opacity > 0);

    if (confettiPieces.length === 0) {
      confettiAnimating = false;
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      return;
    }

    confettiPieces.forEach((p) => {
      ctx.save();
      ctx.translate(p.x, p.y);
      ctx.rotate((p.rotation * Math.PI) / 180);
      ctx.globalAlpha = p.opacity;
      ctx.fillStyle = p.color;
      ctx.fillRect(-p.w / 2, -p.h / 2, p.w, p.h);
      ctx.restore();

      p.x += p.vx;
      p.y += p.vy;
      p.vy += 0.1; // gravity
      p.rotation += p.rotSpeed;
      if (p.y > canvas.height - 50) {
        p.opacity -= 0.02;
      }
    });

    requestAnimationFrame(animateConfetti);
  }

  // ---- Keyboard shortcuts ----
  document.addEventListener('keydown', (e) => {
    // Don't trigger when typing in an input
    if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') return;

    switch (e.key) {
      case '1':
        switchView('focus');
        break;
      case '2':
        switchView('list');
        break;
      case '3':
        switchView('dump');
        break;
      case '4':
        switchView('done');
        break;
      case 'd':
        if (currentView === 'focus') {
          $('focus-complete').click();
        }
        break;
      case 's':
        if (currentView === 'focus') {
          $('focus-skip').click();
        }
        break;
    }
  });

  // ---- Init ----
  function init() {
    initDarkMode();
    setActiveEnergy();
    updateStreak();
    renderCurrentView();

    // Clean up tasks older than 7 days that are completed
    const weekAgo = new Date();
    weekAgo.setDate(weekAgo.getDate() - 7);
    const weekAgoStr = weekAgo.toISOString();
    tasks = tasks.filter(
      (t) => !t.completed || !t.completedAt || t.completedAt > weekAgoStr
    );
    saveTasks();
  }

  init();
})();
