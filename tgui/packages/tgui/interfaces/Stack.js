import { sortBy } from 'common/collections';
import { createSearch } from 'common/string';
import { useRef, useState } from 'react';

import { useBackend } from '../backend';
import {
  Box,
  Button,
  Collapsible,
  Icon,
  Input,
  NoticeBox,
  Section,
  Stack as LayoutStack,
} from '../components';
import { Window } from '../layouts';

const filterRecipes = (recipes, matches) => {
  const filtered = {};
  for (const [title, recipe] of Object.entries(recipes)) {
    if (matches(title)) {
      filtered[title] = recipe;
    } else if (recipe.ref === undefined) {
      const children = filterRecipes(recipe, matches);
      if (Object.keys(children).length) {
        filtered[title] = children;
      }
    }
  }
  return filtered;
};

export const Stack = () => {
  const { data } = useBackend();
  const { amount, recipes = {} } = data;
  const [searchText, setSearchText] = useState('');
  const listRef = useRef(null);

  const isSearching = searchText.trim().length > 0;
  const items = isSearching
    ? filterRecipes(recipes, createSearch(searchText))
    : recipes;
  const height = Math.min(560, Math.max(250, 92 + Object.keys(recipes).length * 40));

  return (
    <Window width={460} height={height}>
      <Window.Content>
        <Section
          fill
          scrollable
          scrollableRef={listRef}
          title={`Available: ${amount}`}
          buttons={(
            <Input
              autoFocus
              width="180px"
              placeholder="Search recipes..."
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
              No recipes found.
            </NoticeBox>
          ) : (
            <RecipeList
              key={isSearching ? 'search' : 'browse'}
              recipes={items}
              isSearching={isSearching} />
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};

const RecipeList = ({ recipes, isSearching }) => {
  const sortedKeys = sortBy(key => key.toLowerCase())(Object.keys(recipes));

  return sortedKeys.map(title => {
    const recipe = recipes[title];
    if (recipe.ref === undefined) {
      return (
        <Collapsible
          key={title}
          color="label"
          title={title}
          open={isSearching}>
          <Box ml={1.5}>
            <RecipeList recipes={recipe} isSearching={isSearching} />
          </Box>
        </Collapsible>
      );
    }
    return <Recipe key={title} title={title} recipe={recipe} />;
  });
};

const formatCost = (amount) => `${amount} material ${amount === 1 ? 'unit' : 'units'}`;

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
        tooltip={`Make ${count} for ${formatCost(multiplier * recipe.req_amount)}`}
        onClick={() => make(multiplier)} />
    );
  });
};

const Recipe = ({ recipe, title }) => {
  const { act, data } = useBackend();
  const {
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
                  src={preview}
                  alt=""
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
