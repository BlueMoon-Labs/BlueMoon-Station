import { BooleanLike } from 'common/react';
import { useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Dropdown, Input, LabeledList, Modal, NoticeBox, NumberInput, Section, Table, Tabs } from '../components';
import { Window } from '../layouts';
import { LibraryBookPreview, LibraryPreview } from './common/LibraryBookPreview';

type InventoryBook = { ref: string; title: string; author: string };
type Loan = { ref: string; title: string; recipient: string; taken: number; due: number; overdue: BooleanLike };
type ArchiveBook = { id: string; title: string; author: string; category: string; ckey: string; flagged: number };
type Manual = { id: string; title: string; forbidden: number };
type LibraryCheckoutData = {
  inventory: InventoryBook[];
  checkouts: Loan[];
  book: string;
  recipient: string;
  period: number;
  checkout_date: number;
  due_date: number;
  connected: BooleanLike;
  archive_loaded: BooleanLike;
  archive_error: string | null;
  archive_books: ArchiveBook[];
  page: number;
  pages: number;
  results: number;
  search_title: string;
  search_author: string;
  search_category: string;
  categories: string[];
  scanner: BooleanLike;
  scan: LibraryPreview | null;
  upload_category: string;
  preview: LibraryPreview | null;
  emagged: BooleanLike;
  printing: BooleanLike;
  admin: BooleanLike;
  manuals: Manual[];
  notice: string | null;
};

const categoryLabels: Record<string, string> = {
  Any: 'Любая',
  Fiction: 'Художественная литература',
  'Non-Fiction': 'Документальная литература',
  Adult: 'Для взрослых',
  Reference: 'Справочники',
  Religion: 'Религия',
};
const categoryLabel = (value: string) => categoryLabels[value] || value;
const categoryOptions = (values: string[]) => values.map((value) => ({
  value,
  displayText: categoryLabel(value),
}));

const tabs = [
  { id: 'inventory', title: 'Каталог', icon: 'book' },
  { id: 'loans', title: 'Выдача', icon: 'address-book' },
  { id: 'archive', title: 'Архив', icon: 'globe' },
  { id: 'upload', title: 'Загрузка', icon: 'upload' },
  { id: 'print', title: 'Печать', icon: 'print' },
];

export const LibraryCheckout = () => {
  const { act, data } = useBackend<LibraryCheckoutData>();
  const [tab, setTab] = useState('inventory');
  return (
    <Window width={900} height={680}>
      <Window.Content scrollable>
        <Section title="Библиотечная система" buttons={
          <Box color={data.connected ? 'good' : 'bad'}>
            {data.connected ? 'Архив подключён' : 'Архив недоступен'}
          </Box>
        }>
          <Tabs>
            {tabs.map((item) => (
              <Tabs.Tab key={item.id} icon={item.icon} selected={tab === item.id} onClick={() => setTab(item.id)}>
                {item.title}
              </Tabs.Tab>
            ))}
          </Tabs>
        </Section>
        {!!data.notice && <NoticeBox>{data.notice}</NoticeBox>}
        {tab === 'inventory' && <Inventory />}
        {tab === 'loans' && <Loans />}
        {tab === 'archive' && <Archive />}
        {tab === 'upload' && <Upload />}
        {tab === 'print' && <Printing />}
        {!!data.preview && tab === 'archive' && (
          <Modal width="700px">
            <Section title="Предпросмотр книги" buttons={
              <Button icon="times" onClick={() => act('close_preview')}>Закрыть</Button>
            }>
              <Box style={{ maxHeight: '460px', overflowY: 'auto' }}>
                <LibraryBookPreview book={data.preview} />
              </Box>
            </Section>
          </Modal>
        )}
      </Window.Content>
    </Window>
  );
};

const Inventory = () => {
  const { act, data } = useBackend<LibraryCheckoutData>();
  const [search, setSearch] = useState('');
  const books = data.inventory.filter((book) => `${book.title} ${book.author}`.toLowerCase().includes(search.toLowerCase()));
  return (
    <Section title={`Общий каталог · ${data.inventory.length}`}>
      <Input fluid mb={1} placeholder="Поиск по названию или автору" value={search} onInput={(_, value) => setSearch(value)} />
      {!data.inventory.length ? (
        <NoticeBox>Добавляйте книги в каталог ручным сканером штрихкодов, привязанным к этому компьютеру.</NoticeBox>
      ) : !books.length ? <NoticeBox>Книги не найдены.</NoticeBox> : (
        <Table>
          <Table.Row header><Table.Cell>Название</Table.Cell><Table.Cell>Автор</Table.Cell><Table.Cell collapsing>Учёт</Table.Cell></Table.Row>
          {books.map((book) => (
            <Table.Row key={book.ref}>
              <Table.Cell py={0.5}>{book.title}</Table.Cell>
              <Table.Cell>{book.author}</Table.Cell>
              <Table.Cell collapsing>
                <Button.Confirm icon="trash" color="bad" tooltip="Удалить запись из каталога" confirmContent="Удалить запись?" onClick={() => act('remove_inventory', { ref: book.ref })} />
              </Table.Cell>
            </Table.Row>
          ))}
        </Table>
      )}
    </Section>
  );
};

const Loans = () => {
  const { act, data } = useBackend<LibraryCheckoutData>();
  return (
    <>
      <Section title="Выдать книгу">
        <LabeledList>
          <LabeledList.Item label="Книга"><Input fluid value={data.book} onChange={(_, value) => act('set_book', { value })} /></LabeledList.Item>
          <LabeledList.Item label="Получатель"><Input fluid value={data.recipient} onChange={(_, value) => act('set_recipient', { value })} /></LabeledList.Item>
          <LabeledList.Item label="Срок выдачи">
            <NumberInput value={data.period} minValue={1} maxValue={60} step={1} unit="мин." onChange={(_, value) => act('set_period', { value })} />
          </LabeledList.Item>
          <LabeledList.Item label="Выдача / возврат">{data.checkout_date} / {data.due_date} мин. смены</LabeledList.Item>
        </LabeledList>
        <Button mt={1} icon="check" disabled={!data.book.trim() || !data.recipient.trim()} onClick={() => act('checkout')}>Зарегистрировать выдачу</Button>
      </Section>
      <Section title={`Выданные книги · ${data.checkouts.length}`}>
        {!data.checkouts.length ? <NoticeBox>Все книги возвращены.</NoticeBox> : (
          <Table>
            <Table.Row header><Table.Cell>Книга / получатель</Table.Cell><Table.Cell>Срок</Table.Cell><Table.Cell collapsing /></Table.Row>
            {data.checkouts.map((loan) => (
              <Table.Row key={loan.ref}>
                <Table.Cell py={1}><Box bold>{loan.title}</Box><Box color="label">{loan.recipient}</Box></Table.Cell>
                <Table.Cell>
                  <Box>Выдана {loan.taken} мин. назад</Box>
                  <Box color={loan.overdue ? 'bad' : 'good'}>{loan.overdue ? `Просрочена на ${Math.abs(loan.due)} мин.` : `Возврат через ${loan.due} мин.`}</Box>
                </Table.Cell>
                <Table.Cell collapsing><Button icon="undo" onClick={() => act('checkin', { ref: loan.ref })}>Принять</Button></Table.Cell>
              </Table.Row>
            ))}
          </Table>
        )}
      </Section>
    </>
  );
};

const Archive = () => {
  const { act, data } = useBackend<LibraryCheckoutData>();
  const [title, setTitle] = useState(data.search_title);
  const [author, setAuthor] = useState(data.search_author);
  const [category, setCategory] = useState(data.search_category);
  const search = () => act('search', { title, author, category });
  return (
    <>
      <Section title="Внешний архив" buttons={
        <Button icon="print" disabled={!data.connected || !!data.printing} onClick={() => act('order')}>Заказ по SS¹³BN</Button>
      }>
        <LabeledList>
          <LabeledList.Item label="Название"><Input fluid value={title} onInput={(_, value) => setTitle(value)} onEnter={search} /></LabeledList.Item>
          <LabeledList.Item label="Автор"><Input fluid value={author} onInput={(_, value) => setAuthor(value)} onEnter={search} /></LabeledList.Item>
          <LabeledList.Item label="Категория"><Dropdown selected={category} options={categoryOptions(['Any', ...data.categories])} onSelected={setCategory} /></LabeledList.Item>
        </LabeledList>
        <Button mt={1} icon="search" disabled={!data.connected} onClick={search}>Найти</Button>
      </Section>
      {!data.connected ? <NoticeBox danger>Нет связи с внешним архивом.</NoticeBox> : data.archive_error ? (
        <NoticeBox danger>{data.archive_error}</NoticeBox>
      ) : !data.archive_loaded ? (
        <NoticeBox>Задайте фильтры и нажмите «Найти».</NoticeBox>
      ) : (
        <Section title={`Найдено книг: ${data.results}`}>
          <Box mb={1}>
            <Button icon="chevron-left" disabled={data.page <= 1} onClick={() => act('page', { value: data.page - 1 })} />
            <NumberInput value={data.page} minValue={1} maxValue={Math.max(1, data.pages)} step={1} onChange={(_, value) => act('page', { value })} />
            <Box inline mx={1}>из {Math.max(1, data.pages)}</Box>
            <Button icon="chevron-right" disabled={data.page >= data.pages} onClick={() => act('page', { value: data.page + 1 })} />
          </Box>
          {!data.archive_books.length ? <NoticeBox>Книги не найдены.</NoticeBox> : (
            <Table>
              <Table.Row header><Table.Cell>Название / автор</Table.Cell><Table.Cell>Категория</Table.Cell><Table.Cell>SS¹³BN</Table.Cell><Table.Cell collapsing>Действия</Table.Cell></Table.Row>
              {data.archive_books.map((book) => (
                <Table.Row key={book.id}>
                  <Table.Cell py={1}><Box bold>{book.title}</Box><Box color="label">{book.author}</Box></Table.Cell>
                  <Table.Cell>{categoryLabel(book.category)}</Table.Cell><Table.Cell>{book.id}</Table.Cell>
                  <Table.Cell collapsing>
                    <Button icon="eye" tooltip="Предпросмотр" onClick={() => act('preview', { id: book.id })} />
                    <Button icon="print" tooltip="Заказать книгу" disabled={data.printing} onClick={() => act('order', { id: book.id })} />
                    <Button icon="flag" color={book.flagged ? 'average' : undefined} tooltip="Пожаловаться на содержимое" onClick={() => act('flag', { id: book.id })} />
                    {!!data.admin && (
                      <>
                        <Button icon="trash" color="bad" tooltip="Удалить книгу" onClick={() => act('delete', { id: book.id })} />
                        <Button icon="user-times" color="bad" tooltip={`Удалить все книги ${book.ckey}`} onClick={() => act('delete_author', { id: book.id })} />
                      </>
                    )}
                  </Table.Cell>
                </Table.Row>
              ))}
            </Table>
          )}
        </Section>
      )}
    </>
  );
};

const Upload = () => {
  const { act, data } = useBackend<LibraryCheckoutData>();
  return (
    <Section title="Загрузка книги в архив">
      {!data.scanner ? <NoticeBox danger>Сканер не найден в радиусе 9 клеток.</NoticeBox> : !data.scan ? (
        <NoticeBox>В памяти сканера нет данных. Вставьте книгу и отсканируйте её.</NoticeBox>
      ) : (
        <>
          <LabeledList>
            <LabeledList.Item label="Название">{data.scan.title}</LabeledList.Item>
            <LabeledList.Item label="Автор"><Input fluid value={data.scan.author} onChange={(_, value) => act('set_upload_author', { value })} /></LabeledList.Item>
            <LabeledList.Item label="Категория"><Dropdown selected={data.upload_category} options={categoryOptions(data.categories)} onSelected={(value) => act('set_upload_category', { value })} /></LabeledList.Item>
          </LabeledList>
          <Button my={1} icon="upload" disabled={!data.connected} onClick={() => act('upload')}>Загрузить в архив</Button>
          {!data.connected && <NoticeBox danger>Для загрузки требуется связь с архивом.</NoticeBox>}
          <LibraryBookPreview book={data.scan} />
        </>
      )}
    </Section>
  );
};

const Printing = () => {
  const { act, data } = useBackend<LibraryCheckoutData>();
  const [search, setSearch] = useState('');
  const manuals = data.manuals.filter((manual) => manual.forbidden !== 1 && (manual.forbidden !== 2 || data.emagged) && manual.title.toLowerCase().includes(search.toLowerCase()));
  return (
    <>
      <Section title="Принтер" buttons={<Button icon="print" disabled={data.printing} onClick={() => act('print_bible')}>Печать Библии</Button>}>
        <Box color={data.printing ? 'average' : 'good'}>{data.printing ? 'Принтер готовится к следующему заказу…' : 'Принтер готов к работе.'}</Box>
      </Section>
      <Section title="Руководства">
        <Input fluid mb={1} placeholder="Поиск руководства" value={search} onInput={(_, value) => setSearch(value)} />
        {!manuals.length && <NoticeBox>Руководства не найдены.</NoticeBox>}
        {manuals.map((manual) => (
          <Box key={manual.id} mb={0.5}>
            <Button icon="print" disabled={data.printing} onClick={() => act('order', { id: manual.id })}>{manual.title}</Button>
          </Box>
        ))}
      </Section>
      {!!data.emagged && (
        <Section title="Хранилище запретных знаний">
          <Button icon="skull" color="bad" onClick={() => act('forbidden_lore')}>Открыть хранилище</Button>
        </Section>
      )}
    </>
  );
};
