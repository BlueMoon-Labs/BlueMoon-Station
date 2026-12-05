import { classes } from 'common/react';
import { useRef, useState } from 'react';
import { Box, Tooltip } from 'tgui/components';

import { splitTerms } from '../chat/messageFilters';

const parseTerms = text => String(text || '')
  .split(',')
  .map(term => term.trim())
  .filter(Boolean);

// Без пробела после запятой: в лимит набора влезает больше слов.
const joinTerms = terms => terms.join(',');

/**
 * Слова через запятую плашками: длинный список переносится по строкам,
 * а не уезжает за край поля. Enter или запятая добавляют слово,
 * клик по плашке возвращает его в поле для правки.
 */
export const TermEditor = props => {
  const { value, max, color, placeholder, onChange, children } = props;
  const terms = parseTerms(value);
  const [draft, setDraft] = useState('');
  const [refused, setRefused] = useState(false);
  const inputRef = useRef(null);
  const commit = (base, text) => {
    const known = new Set(base.map(term => term.toLowerCase()));
    const added = [];
    for (const term of parseTerms(text)) {
      if (!known.has(term.toLowerCase())) {
        known.add(term.toLowerCase());
        added.push(term);
      }
    }
    const next = joinTerms([...base, ...added]);
    if (next.length > max) {
      setRefused(true);
      return false;
    }
    setRefused(false);
    setDraft('');
    if (next !== value) {
      onChange(next);
    }
    return true;
  };
  const edit = index => {
    const rest = terms.filter((_, i) => i !== index);
    const pending = draft.trim() ? commit(rest, draft) : true;
    if (!pending) {
      return;
    }
    if (!draft.trim()) {
      onChange(joinTerms(rest));
    }
    setDraft(terms[index]);
    setRefused(false);
    inputRef.current?.focus();
  };
  const remove = index => {
    onChange(joinTerms(terms.filter((_, i) => i !== index)));
    setRefused(false);
  };
  const used = joinTerms(terms).length;
  const draftLength = draft.trim() ? draft.trim().length + (used ? 1 : 0) : 0;
  const over = used + draftLength > max;
  return (
    <Box className="TermEditor">
      <div
        className={classes([
          'Input',
          'TermEditor__field',
          (refused || over) && 'TermEditor__field--over',
        ])}
        onMouseDown={e => {
          if (e.target === e.currentTarget) {
            e.preventDefault();
            inputRef.current?.focus();
          }
        }}>
        {terms.map((term, index) => {
          const short = splitTerms(term).length === 0;
          return (
            <span
              key={term + index}
              className={classes([
                'TermEditor__term',
                short && 'TermEditor__term--short',
              ])}
              style={color ? { '--term-color': color } : undefined}>
              <Tooltip
                content={short
                  ? 'Короче двух знаков: не ищется. Нажмите, чтобы исправить'
                  : 'Нажмите, чтобы исправить'}>
                <span
                  className="TermEditor__text"
                  onClick={() => edit(index)}>
                  {term}
                </span>
              </Tooltip>
              <span
                className="TermEditor__remove"
                title="Убрать"
                onClick={() => remove(index)}>
                ×
              </span>
            </span>
          );
        })}
        <input
          ref={inputRef}
          className="TermEditor__input"
          value={draft}
          placeholder={terms.length ? '' : placeholder}
          size={Math.max(4, draft.length + 1)}
          onChange={e => {
            const text = e.target.value;
            setRefused(false);
            if (text.includes(',')) {
              if (!commit(terms, text)) {
                setDraft(text);
              }
              return;
            }
            setDraft(text);
          }}
          onKeyDown={e => {
            if (e.nativeEvent?.isComposing) {
              return;
            }
            if (e.key === 'Enter') {
              e.preventDefault();
              commit(terms, draft);
            }
            else if (e.key === 'Backspace' && !draft && terms.length) {
              e.preventDefault();
              edit(terms.length - 1);
            }
            else if (e.key === 'Escape') {
              setDraft('');
              setRefused(false);
              e.target.blur();
            }
          }}
          onBlur={() => draft.trim() && commit(terms, draft)}
        />
      </div>
      <div className="TermEditor__footer">
        {children}
        <span
          className={classes([
            'TermEditor__count',
            (refused || over) && 'TermEditor__count--over',
          ])}>
          {refused || over
            ? `Не влезает: ${used + draftLength} из ${max} знаков`
            : `${used} из ${max}`}
        </span>
      </div>
    </Box>
  );
};
