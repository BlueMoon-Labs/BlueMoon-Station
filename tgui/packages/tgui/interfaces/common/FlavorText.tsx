import { memo } from 'react';

import { Box } from '../../components';
import { sanitizeHtml } from '../../sanitize';

// Только разметка, которую создаёт format_flavor_for_tgui.
const flavorMarkup = {
  ALLOWED_TAGS: [
    'b', 'br', 'center', 'font', 'h2', 'h3', 'h4', 'h5', 'hr', 'i', 'li', 'ul',
  ],
  ALLOWED_ATTR: ['color', 'size'],
  ALLOW_ARIA_ATTR: false,
  ALLOW_DATA_ATTR: false,
};

export const FlavorText = memo(({ html }: { html: string }) => (
  <Box
    style={{ overflowWrap: 'anywhere' }}
    dangerouslySetInnerHTML={{ __html: sanitizeHtml(html, flavorMarkup) }}
  />
));
