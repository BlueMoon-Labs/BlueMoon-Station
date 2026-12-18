import { useBackend } from '../backend';
import { Box, Button, NoticeBox, Section } from '../components';
import { Window } from '../layouts';
import { LibraryBookPreview, LibraryPreview } from './common/LibraryBookPreview';

type LibraryScannerData = {
  books: string[];
  scan: LibraryPreview | null;
};

export const LibraryScanner = () => {
  const { act, data } = useBackend<LibraryScannerData>();
  return (
    <Window width={560} height={600}>
      <Window.Content scrollable>
        <Section title="Книги в сканере" buttons={
          <Button icon="eject" disabled={!data.books.length} onClick={() => act('eject')}>
            Извлечь
          </Button>
        }>
          {data.books.length ? data.books.map((title, index) => (
            <Box key={index} mb={1}>{title}</Box>
          )) : <NoticeBox>Вставьте книгу в сканер.</NoticeBox>}
          <Button icon="expand" disabled={!data.books.length} onClick={() => act('scan')}>
            Сканировать
          </Button>
        </Section>
        <Section title="Память сканера" buttons={
          <Button.Confirm icon="trash" disabled={!data.scan} confirmContent="Очистить?" onClick={() => act('clear')}>
            Очистить память
          </Button.Confirm>
        }>
          {data.scan ? (
            <>
              <NoticeBox success>Скан готов к загрузке через библиотечный компьютер.</NoticeBox>
              <LibraryBookPreview book={data.scan} />
            </>
          ) : <NoticeBox>В памяти нет данных. Нажмите «Сканировать» после загрузки книги.</NoticeBox>}
        </Section>
      </Window.Content>
    </Window>
  );
};
