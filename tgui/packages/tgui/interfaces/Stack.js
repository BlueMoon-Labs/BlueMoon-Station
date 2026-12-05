import { sortBy } from 'common/collections';
import { plural } from 'common/ru/plural';
import { createSearch } from 'common/string';
import { useEffect, useRef, useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  Icon,
  Input,
  NoticeBox,
  Section,
  Stack as LayoutStack,
} from '../components';
import { Window } from '../layouts';

const isCategory = (node) => node && node.recipes !== undefined && node.ref === undefined;

const filterRecipes = (recipes, matches) => {
  const filtered = {};
  for (const [key, node] of Object.entries(recipes)) {
    const title = node.title || '';
    if (isCategory(node)) {
      const children = filterRecipes(node.recipes || {}, matches);
      // Категория попадает в результат, если совпал её заголовок или есть совпавшие дети.
      if (matches(title) || Object.keys(children).length) {
        filtered[key] = {
          ...node,
          recipes: matches(title) ? node.recipes : children,
        };
      }
    } else if (matches(title)) {
      filtered[key] = node;
    }
  }
  return filtered;
};

export const Stack = () => {
  const { data } = useBackend();
  const { amount, recipes = {} } = data;
  const [searchText, setSearchText] = useState('');
  const listRef = useRef(null);

  const normalizedSearch = searchText.trim().toLowerCase();
  const isSearching = normalizedSearch.length > 0;
  const items = isSearching
    ? filterRecipes(recipes, createSearch(normalizedSearch))
    : recipes;
  const height = Math.min(560, Math.max(250, 92 + Object.keys(recipes).length * 40));

  return (
    <Window width={460} height={height}>
      <Window.Content>
        <Section
          fill
          scrollable
          scrollableRef={listRef}
          title={`Доступно: ${amount}`}
          buttons={(
            <Input
              autoFocus
              width="180px"
              placeholder="Поиск рецептов…"
              value={searchText}
              onInput={(_, value) => {
                setSearchText(value);
                if (listRef.current) {
                  listRef.current.scrollTop = 0;
                }
              }} />
          )}>
          {Object.keys(items).length === 0 ? (
            <NoticeBox>
              Рецепты не найдены.
            </NoticeBox>
          ) : (
            <RecipeList recipes={items} isSearching={isSearching} />
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};

const RecipeList = ({ recipes, isSearching }) => {
  // Сначала категории, затем рецепты; внутри каждой группы — по алфавиту.
  const sortedKeys = sortBy(
    key => (isCategory(recipes[key]) ? 0 : 1),
    key => (recipes[key].title || '').toLowerCase(),
  )(Object.keys(recipes));

  return sortedKeys.map(key => {
    const node = recipes[key];
    if (isCategory(node)) {
      return (
        <RecipeCategory
          key={key}
          title={node.title}
          recipes={node.recipes || {}}
          isSearching={isSearching} />
      );
    }
    return <Recipe key={node.ref || key} recipe={node} />;
  });
};

const RecipeCategory = ({ title, recipes, isSearching }) => {
  const [open, setOpen] = useState(false);

  useEffect(() => {
    if (isSearching) {
      setOpen(true);
    }
  }, [isSearching]);

  return (
    <Box mb={1}>
      <div className="Table">
        <div className="Table__cell">
          <Button
            fluid
            color="label"
            icon={open ? 'chevron-down' : 'chevron-right'}
            onClick={() => setOpen(value => !value)}>
            {title}
          </Button>
        </div>
      </div>
      {open && (
        <Box mt={1} ml={1.5}>
          <RecipeList recipes={recipes} isSearching={isSearching} />
        </Box>
      )}
    </Box>
  );
};

const formatCost = (amount) => `${amount} ${plural(amount, 'материал', 'материала', 'материалов')}`;

const Multipliers = ({ recipe, maxMultiplier, make }) => {
  const multipliers = [5, 10, 25].filter(multiplier => multiplier <= maxMultiplier);
  if (!multipliers.includes(maxMultiplier)) {
    multipliers.push(maxMultiplier);
  }

  return multipliers.map(multiplier => {
    const count = multiplier * recipe.res_amount;
    return (
      <Button
        key={multiplier}
        content={`×${count}`}
        tooltip={`Создать ${count} за ${formatCost(multiplier * recipe.req_amount)}`}
        onClick={() => make(multiplier)} />
    );
  });
};

const Recipe = ({ recipe }) => {
  const { act, data } = useBackend();
  const {
    title,
    res_amount,
    max_res_amount,
    req_amount,
    preview,
    ref,
  } = recipe;
  const [failedPreview, setFailedPreview] = useState(null);

  const canBuild = data.amount >= req_amount;
  const maxMultiplier = Math.min(
    Math.floor(data.amount / req_amount),
    Math.floor(max_res_amount / res_amount),
  );
  const make = (multiplier) => act('make', { ref, multiplier });

  return (
    <LayoutStack align="center" mb={1}>
      <LayoutStack.Item grow={1} minWidth={0}>
        <Button
          fluid
          disabled={!canBuild}
          style={{ whiteSpace: 'normal' }}
          onClick={() => make(1)}>
          <LayoutStack align="center" py={0.5}>
            <LayoutStack.Item
              shrink={0}
              width="32px"
              height="32px"
              lineHeight="32px"
              textAlign="center"
              backgroundColor="rgba(0, 0, 0, 0.25)"
              style={{ borderRadius: '3px' }}
              aria-hidden="true">
              {preview && preview !== failedPreview ? (
                <img
                  key={preview}
                  src={preview}
                  alt=""
                  draggable={false}
                  style={{
                    display: 'block',
                    width: '100%',
                    height: '100%',
                    objectFit: 'contain',
                    imageRendering: 'pixelated',
                  }}
                  onError={() => setFailedPreview(preview)} />
              ) : (
                <Icon name="wrench" />
              )}
            </LayoutStack.Item>
            <LayoutStack.Item grow={1} minWidth={0} lineHeight={1.25}>
              <Box bold style={{ overflowWrap: 'anywhere' }}>
                {res_amount > 1 ? `${res_amount} × ${title}` : title}
              </Box>
              <Box fontSize={0.9} opacity={0.85}>
                {formatCost(req_amount)}
              </Box>
            </LayoutStack.Item>
          </LayoutStack>
        </Button>
      </LayoutStack.Item>
      {maxMultiplier > 1 && (
        <LayoutStack.Item shrink={0}>
          <Multipliers recipe={recipe} maxMultiplier={maxMultiplier} make={make} />
        </LayoutStack.Item>
      )}
    </LayoutStack>
  );
};
