import { BooleanLike } from 'common/react';

import { Box, NoticeBox } from '../../components';
import { PaperHtml } from './PaperMarkup';

export type LibraryPreview = {
  title: string;
  author: string;
  content: string;
  readable: BooleanLike;
};

export const LibraryBookPreview = ({ book }: { book: LibraryPreview }) => (
  <Box p={2} backgroundColor="#dddddd" color="#161616" style={{ overflowWrap: 'anywhere' }}>
    <Box bold fontSize="125%" mb={1}>{book.title}</Box>
    <Box italic mb={2}>Автор: {book.author}</Box>
    {!book.readable ? (
      <NoticeBox>Вы не можете прочитать содержимое книги.</NoticeBox>
    ) : book.content ? (
      <PaperHtml text={book.content} />
    ) : (
      <NoticeBox>Книга пуста.</NoticeBox>
    )}
  </Box>
);
