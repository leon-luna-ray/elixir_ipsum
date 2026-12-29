const form = document.querySelector('#lorem-form');

if (form) {
  const { count, seed } = form.elements;
  const hint = document.querySelector('#count-hint');
  const status = document.querySelector('#status');
  const output = document.querySelector('#output');
  const urlText = document.querySelector('#request-url');
  const curlText = document.querySelector('#request-curl');
  let pending;

  const syncCount = () => {
    const type = form.querySelector('[name=type]:checked');
    const max = Number(type.dataset.max);
    count.disabled = max === 1;
    count.max = max;
    if (Number(count.value) > max && max > 1) count.value = max;
    hint.textContent = max === 1 ? 'Always one' : `Up to ${max}`;
  };

  const requestUrl = () => {
    const params = new URLSearchParams(new FormData(form));
    if (!seed.value) params.delete('seed');
    return `${location.origin}${new URL(form.action).pathname}?${params}`;
  };

  const showRequest = () => {
    const url = requestUrl();
    urlText.textContent = url;
    curlText.textContent = `curl "${url}"`;
  };

  const showStatus = (text, state = 'ok') => {
    status.textContent = text;
    status.dataset.state = state;
  };

  const send = async () => {
    pending?.abort();
    const request = new AbortController();
    pending = request;
    const started = performance.now();

    try {
      const response = await fetch(requestUrl(), { signal: request.signal });
      const body = await response.text();
      const time = Math.round(performance.now() - started);
      const isJson = response.headers.get('content-type')?.includes('json');

      output.textContent = isJson ? JSON.stringify(JSON.parse(body), null, 2) : body;
      output.scrollTop = 0;
      showStatus(`${response.status} in ${time} ms`, response.ok ? 'ok' : 'error');
    } catch (error) {
      if (error.name !== 'AbortError') showStatus('Could not reach the API. Try again.', 'error');
    }
  };

  const update = () => {
    syncCount();
    if (!form.checkValidity()) return;
    showRequest();
    send();
  };

  form.addEventListener('change', update);
  form.addEventListener('submit', (event) => {
    event.preventDefault();
    update();
  });

  for (const button of document.querySelectorAll('[data-copy]')) {
    const label = button.firstChild;
    button.hidden = false;
    button.addEventListener('click', async () => {
      try {
        await navigator.clipboard.writeText(document.getElementById(button.dataset.copy).textContent.trim());
        label.textContent = 'Copied';
      } catch {
        label.textContent = 'Failed';
      }
      setTimeout(() => (label.textContent = 'Copy'), 1500);
    });
  }

  syncCount();
  showRequest();
}
