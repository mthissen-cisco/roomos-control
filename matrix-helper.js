/**
 * Multi Matrix Helper - RoomOS macro
 *
 * Adds a "Matrix" panel to the Navigator / Touch screen that lets the user
 *   1. pick an HDMI input
 *   2. pick a video output
 * and routes the input to that output with xCommand Video Matrix Assign.
 *
 * The panel is generated from the device's own connectors, so it adapts to
 * Room Kit, Codec Pro, Room Bar, Desk Pro, Board, etc. without editing.
 *
 * xAPI reference: https://roomos.cisco.com/xapi
 *   xCommand Video Matrix Assign / Reset
 *   xStatus  Video Input Connector / Video Output Connector
 */
import xapi from 'xapi';

const CONFIG = {
  panelId: 'matrix_helper',
  panelName: 'Matrix',
  panelIcon: 'Tv',
  panelColor: '#1170CF',
  panelLocation: 'HomeScreenAndCallControls', // HomeScreen | CallControls | HomeScreenAndCallControls | ControlPanel
  inputTypes: ['HDMI'],          // add 'USBC-DP' etc. to offer more connector types
  onlyConnectedOutputs: false,   // true = hide outputs without a display attached
  defaultMode: 'Replace',        // Replace | Add
  defaultLayout: 'Equal',        // Equal | Prominent
  // Optional custom labels, e.g. { 1: 'Laptop', 2: 'Camera PC' }. Falls back to xConfiguration Video Input Connector Name.
  inputLabels: {},
  outputLabels: {},              // e.g. { 1: 'Left screen', 2: 'Right screen' }
};

const W = {
  input: CONFIG.panelId + '_input',
  output: CONFIG.panelId + '_output',
  mode: CONFIG.panelId + '_mode',
  layout: CONFIG.panelId + '_layout',
  resetOutput: CONFIG.panelId + '_reset_output',
  resetAll: CONFIG.panelId + '_reset_all',
  status: CONFIG.panelId + '_status',
};

const MODE_ITEMS = [
  { key: 'Replace', name: 'Replace' },
  { key: 'Add', name: 'Add (multi)' },
];

const LAYOUT_ITEMS = [
  { key: 'Equal', name: 'Equal' },
  { key: 'Prominent', name: 'Prominent' },
];

const state = {
  inputs: [],   // [{ connectorId, sourceId, label }]
  outputs: [],  // [{ connectorId, label }]
  input: null,  // selected input connector id
  output: null, // selected output connector id
  mode: CONFIG.defaultMode,
  layout: CONFIG.defaultLayout,
  routes: {},   // outputId -> [input connector ids]
};

function asArray(v) {
  if (Array.isArray(v)) return v;
  return v ? [v] : [];
}

function escapeXml(s) {
  return String(s)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');
}

function tag(name, content) {
  return '<' + name + '>' + content + '</' + name + '>';
}

async function discoverConnectors() {
  const results = await Promise.all([
    xapi.Status.Video.Input.Connector.get().catch(function () { return []; }),
    xapi.Config.Video.Input.Connector.get().catch(function () { return []; }),
    xapi.Status.Video.Output.Connector.get().catch(function () { return []; }),
  ]);
  const inStatus = asArray(results[0]);
  const inConfig = asArray(results[1]);
  const outStatus = asArray(results[2]);

  const configNames = {};
  inConfig.forEach(function (c) { configNames[c.id] = c.Name; });

  state.inputs = inStatus
    .filter(function (c) { return CONFIG.inputTypes.indexOf(c.Type) !== -1; })
    .map(function (c) {
      const id = Number(c.id);
      const name = CONFIG.inputLabels[id] || configNames[id];
      return {
        connectorId: id,
        sourceId: Number(c.SourceId) || id,
        label: name ? name : 'HDMI ' + id,
      };
    });

  state.outputs = outStatus
    .filter(function (c) { return !CONFIG.onlyConnectedOutputs || c.Connected === 'True'; })
    .map(function (c) {
      const id = Number(c.id);
      return { connectorId: id, label: CONFIG.outputLabels[id] || 'Output ' + id };
    });
}

function groupButtonRow(rowName, widgetId, items) {
  const columns = Math.min(Math.max(items.length, 1), 4);
  let values = '';
  items.forEach(function (i) {
    values += tag('Value', tag('Key', escapeXml(i.key)) + tag('Name', escapeXml(i.name)));
  });
  return tag('Row',
    tag('Name', escapeXml(rowName)) +
    tag('Widget',
      tag('WidgetId', widgetId) +
      tag('Type', 'GroupButton') +
      tag('Options', 'size=4;columns=' + columns) +
      tag('ValueSpace', values)));
}

function buttonWidget(widgetId, name) {
  return tag('Widget',
    tag('WidgetId', widgetId) +
    tag('Name', escapeXml(name)) +
    tag('Type', 'Button') +
    tag('Options', 'size=2'));
}

function textWidget(widgetId, name) {
  return tag('Widget',
    tag('WidgetId', widgetId) +
    tag('Name', escapeXml(name)) +
    tag('Type', 'Text') +
    tag('Options', 'size=4;fontSize=small;align=left'));
}

function buildPanelXml() {
  const inputItems = state.inputs.length
    ? state.inputs.map(function (i) { return { key: i.connectorId, name: i.label }; })
    : [{ key: 0, name: 'No HDMI input found' }];
  const outputItems = state.outputs.length
    ? state.outputs.map(function (o) { return { key: o.connectorId, name: o.label }; })
    : [{ key: 0, name: 'No output found' }];

  const page = tag('Page',
    tag('Name', 'Video Matrix') +
    groupButtonRow('1. HDMI input', W.input, inputItems) +
    groupButtonRow('2. Output', W.output, outputItems) +
    groupButtonRow('Mode', W.mode, MODE_ITEMS) +
    groupButtonRow('Layout', W.layout, LAYOUT_ITEMS) +
    tag('Row', tag('Name', 'Reset') +
      buttonWidget(W.resetOutput, 'Reset output') +
      buttonWidget(W.resetAll, 'Reset all')) +
    tag('Row', tag('Name', 'Status') +
      textWidget(W.status, 'Select an input and an output')) +
    tag('Options', 'hideRowNames=0'));

  const panel = tag('Panel',
    tag('PanelId', CONFIG.panelId) +
    tag('Location', CONFIG.panelLocation) +
    tag('Icon', CONFIG.panelIcon) +
    tag('Color', CONFIG.panelColor) +
    tag('Name', escapeXml(CONFIG.panelName)) +
    tag('ActivityType', 'Custom') +
    page);

  return tag('Extensions', tag('Version', '1.11') + panel);
}

async function setWidget(widgetId, value) {
  try {
    if (value === null || value === undefined) {
      await xapi.Command.UserInterface.Extensions.Widget.UnsetValue({ WidgetId: widgetId });
    } else {
      await xapi.Command.UserInterface.Extensions.Widget.SetValue({ WidgetId: widgetId, Value: String(value) });
    }
  } catch (e) {
    // Widget may not exist while the panel is being rebuilt
  }
}

function inputLabel(id) {
  const found = state.inputs.find(function (i) { return i.connectorId === id; });
  return found ? found.label : 'Input ' + id;
}

function outputLabel(id) {
  const found = state.outputs.find(function (o) { return o.connectorId === id; });
  return found ? found.label : 'Output ' + id;
}

function statusText() {
  const routed = Object.keys(state.routes)
    .filter(function (o) { return state.routes[o].length > 0; })
    .map(function (o) { return outputLabel(Number(o)) + ': ' + state.routes[o].map(inputLabel).join(' + '); });
  return routed.length ? routed.join(' | ') : 'No matrix routing active (default layout)';
}

async function syncUi() {
  await Promise.all([
    setWidget(W.input, state.input),
    setWidget(W.output, state.output),
    setWidget(W.mode, state.mode),
    setWidget(W.layout, state.layout),
    setWidget(W.status, statusText()),
  ]);
}

async function buildPanel() {
  await discoverConnectors();
  await xapi.Command.UserInterface.Extensions.Panel.Save({ PanelId: CONFIG.panelId }, buildPanelXml());

  // Drop selections that no longer exist after a rebuild
  if (!state.inputs.some(function (i) { return i.connectorId === state.input; })) state.input = null;
  if (!state.outputs.some(function (o) { return o.connectorId === state.output; })) state.output = null;

  await syncUi();
  console.log('Matrix panel ready: ' + state.inputs.length + ' input(s), ' + state.outputs.length + ' output(s)');
}

async function assign() {
  if (!state.input || !state.output) return;
  const input = state.inputs.find(function (i) { return i.connectorId === state.input; });
  if (!input) return;

  try {
    await xapi.Command.Video.Matrix.Assign({
      Output: state.output,
      SourceId: input.sourceId,
      Mode: state.mode,
      Layout: state.layout,
    });

    const current = state.routes[state.output] || [];
    if (state.mode === 'Add') {
      state.routes[state.output] = current
        .filter(function (id) { return id !== input.connectorId; })
        .concat([input.connectorId]);
    } else {
      state.routes[state.output] = [input.connectorId];
    }

    console.log('Matrix: ' + input.label + ' (source ' + input.sourceId + ') -> output ' + state.output +
      ' [' + state.mode + '/' + state.layout + ']');
    await setWidget(W.status, statusText());
  } catch (e) {
    console.error('Video Matrix Assign failed', e);
    await setWidget(W.status, 'Failed: ' + (e.message || JSON.stringify(e)));
  }
}

async function reset(output) {
  try {
    if (output) {
      await xapi.Command.Video.Matrix.Reset({ Output: output });
      delete state.routes[output];
    } else {
      await xapi.Command.Video.Matrix.Reset();
      state.routes = {};
    }
    await setWidget(W.status, statusText());
  } catch (e) {
    console.error('Video Matrix Reset failed', e);
    await setWidget(W.status, 'Reset failed: ' + (e.message || JSON.stringify(e)));
  }
}

async function onWidgetAction(event) {
  const widgetId = event.WidgetId;
  const type = event.Type;
  const value = event.Value;

  if (type === 'pressed') {
    if (widgetId === W.input) {
      state.input = Number(value) || null;
      await assign();
    } else if (widgetId === W.output) {
      state.output = Number(value) || null;
      await assign();
    } else if (widgetId === W.mode) {
      state.mode = value;
    } else if (widgetId === W.layout) {
      state.layout = value;
    }
    return;
  }

  if (type === 'clicked') {
    if (widgetId === W.resetOutput) {
      if (state.output) await reset(state.output);
      else await setWidget(W.status, 'Select an output to reset');
    } else if (widgetId === W.resetAll) {
      await reset(null);
    }
  }
}

let rebuildTimer = null;
function scheduleRebuild() {
  clearTimeout(rebuildTimer);
  rebuildTimer = setTimeout(function () {
    buildPanel().catch(function (e) { console.error('Panel rebuild failed', e); });
  }, 2000);
}

async function init() {
  await buildPanel();

  xapi.Event.UserInterface.Extensions.Widget.Action.on(onWidgetAction);
  xapi.Event.UserInterface.Extensions.Panel.Clicked.on(function (e) {
    if (e.PanelId === CONFIG.panelId) syncUi();
  });

  // Rebuild when displays are plugged/unplugged or input names change
  xapi.Status.Video.Output.Connector.Connected.on(scheduleRebuild);
  xapi.Config.Video.Input.Connector.Name.on(scheduleRebuild);
}

init().catch(function (e) { console.error('Matrix helper failed to start', e); });
