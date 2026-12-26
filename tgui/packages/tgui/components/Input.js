/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { KEY_ENTER, KEY_ESCAPE } from 'common/keycodes';
import { classes } from 'common/react';
import { Component, createRef } from 'react';

import { Box } from './Box';

export const toInputValue = value => (
  typeof value !== 'number' && typeof value !== 'string'
    ? ''
    : String(value)
);

export const focusInputOnMount = (input, autoSelect) => {
  let controller;
  let timeout;
  const cleanup = () => {
    cancelAnimationFrame(frame);
    clearTimeout(timeout);
    controller?.abort();
  };
  const frame = requestAnimationFrame(() => {
    input.focus();
    if (!autoSelect || !input.value) {
      return;
    }
    input.select();
    // BYOND может сбросить выделение при открытии окна. Восстанавливаем
    // его только до первого действия пользователя или потери фокуса.
    controller = new AbortController();
    const { signal } = controller;
    for (const event of ['mousedown', 'keydown', 'input', 'paste', 'blur']) {
      input.addEventListener(event, cleanup, { signal });
    }
    document.addEventListener('selectionchange', () => {
      if (document.activeElement === input && input.selectionStart === input.selectionEnd && input.value) {
        input.select();
      }
    }, { signal });
    timeout = setTimeout(cleanup, 1000);
  });
  return cleanup;
};

export class Input extends Component {
  constructor() {
    super();
    this.inputRef = createRef();
    this.state = {
      editing: false,
    };
    this.handleInput = e => {
      const { editing } = this.state;
      const { onInput } = this.props;
      if (!editing) {
        this.setEditing(true);
      }
      if (onInput) {
        onInput(e, e.target.value);
      }
    };
    this.handleFocus = e => {
      const { editing } = this.state;
      if (!editing) {
        this.setEditing(true);
      }
    };
    this.handleBlur = e => {
      const { editing } = this.state;
      const { onChange } = this.props;
      if (editing) {
        this.setEditing(false);
        if (onChange) {
          onChange(e, e.target.value);
        }
      }
    };
    this.handleCompositionEnd = e => {
      const { onInput } = this.props;
      if (onInput) {
        onInput(e, e.target.value);
      }
    };
    this.handleKeyDown = e => {
      const { onInput, onChange, onEnter } = this.props;
      if (e.key === KEY_ENTER) {
        this.setEditing(false);
        if (onChange) {
          onChange(e, e.target.value);
        }
        if (onInput) {
          onInput(e, e.target.value);
        }
        if (onEnter) {
          onEnter(e, e.target.value);
        }
        if (this.props.selfClear) {
          e.target.value = '';
        } else {
          e.target.blur();
        }
        return;
      }
      if (e.key === KEY_ESCAPE) {
        this.setEditing(false);
        e.target.value = toInputValue(this.props.value);
        e.target.blur();
        return;
      }
    };
  }

  componentDidMount() {
    const nextValue = this.props.value;
    const input = this.inputRef.current;
    if (input) {
      input.value = toInputValue(nextValue);
    }
    if (this.props.autoFocus || this.props.autoSelect) {
      this.setState({ editing: true }, () => {
        this.cancelFocus = focusInputOnMount(input, this.props.autoSelect);
      });
    }
  }

  componentWillUnmount() {
    this.cancelFocus?.();
  }

  shouldComponentUpdate(nextProps, nextState) {
    // While editing, block re-renders from periodic TGUI state updates
    // to prevent Inferno's DOM patching from resetting input selection
    if (this.state.editing && nextState.editing) {
      return false;
    }
    return true;
  }

  componentDidUpdate(prevProps) {
    const { editing } = this.state;
    const prevValue = prevProps.value;
    const nextValue = this.props.value;
    const input = this.inputRef.current;
    if (input && !editing && prevValue !== nextValue) {
      input.value = toInputValue(nextValue);
    }
  }

  setEditing(editing) {
    this.setState({ editing });
  }

  render() {
    const { props } = this;
    // Input only props
    const {
      autoFocus,
      autoSelect,
      selfClear,
      onInput,
      onChange,
      onEnter,
      value,
      maxLength,
      placeholder,
      ...boxProps
    } = props;
    // Box props
    const {
      className,
      fluid,
      monospace,
      ...rest
    } = boxProps;
    return (
      <Box
        className={classes([
          'Input',
          fluid && 'Input--fluid',
          monospace && 'Input--monospace',
          className,
        ])}
        {...rest}>
        <div className="Input__baseline">
          .
        </div>
        <input
          ref={this.inputRef}
          className="Input__input"
          placeholder={placeholder}
          onInput={this.handleInput}
          onCompositionEnd={this.handleCompositionEnd}
          onFocus={this.handleFocus}
          onBlur={this.handleBlur}
          onKeyDown={this.handleKeyDown}
          maxLength={maxLength} />
      </Box>
    );
  }
}
