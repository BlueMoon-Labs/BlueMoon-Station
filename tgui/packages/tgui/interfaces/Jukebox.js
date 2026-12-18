import { useState } from 'react';

import { useBackend, useSharedState } from '../backend';
import {
  Box,
  Button,
  Dropdown,
  Icon,
  Input,
  Knob,
  LabeledList,
  NumberInput,
  Section,
  Stack,
  Tabs,
} from '../components';
import { Window } from '../layouts';

const JukeboxPlayer = (props) => {
  const {
    active,
    track_selected,
    track_title,
    track_artist,
    track_cover,
    track_length,
    has_access,
    is_emagged,
    volume,
    act,
  } = props;
  return (
    <Stack align="center">
      <Stack.Item>
        <Box className={`Jukebox__album${active ? ' Jukebox__album--playing' : ''}`}>
          <Box className="Jukebox__sleeve">
            {track_cover ? (
              <img src={track_cover} alt="" />
            ) : (
              <Icon name="music" size={2} />
            )}
          </Box>
          <Box
            className={`Jukebox__vinyl${has_access ? ' Jukebox__vinyl--clickable' : ''}`}
            title={has_access
              ? (active ? 'Нажмите, чтобы остановить' : 'Нажмите, чтобы включить')
              : undefined}
            onClick={has_access ? () => act('toggle') : undefined}>
            <Box className="Jukebox__vinyl-disc" />
          </Box>
        </Box>
      </Stack.Item>
      <Stack.Item>
        <LabeledList>
          <LabeledList.Item label="Текущий трек">
            {track_title || track_selected || 'Трек не выбран'}
          </LabeledList.Item>
          {!!track_artist && (
            <LabeledList.Item label="Исполнитель">
              {track_artist}
            </LabeledList.Item>
          )}
          <LabeledList.Item label="Продолжительность">
            {track_length || 'Трек не выбран'}
          </LabeledList.Item>
        </LabeledList>
      </Stack.Item>
      <Stack.Item grow />
      <Stack.Item>
        <Box textAlign="center">
          <Knob
            size={2.4}
            color={volume > 750 ? 'red' : 'green'}
            value={volume}
            unit="%"
            minValue={0}
            maxValue={is_emagged ? 1000 : 100}
            step={1}
            disabled={!has_access}
            onDrag={(e, value) => act('set_volume', { volume: value })}
          />
          <Box>
            <Button
              color="transparent"
              icon="undo"
              disabled={!has_access}
              onClick={() => act('set_volume', { volume: 'reset' })}
            />
            <Button
              color="transparent"
              icon="fast-backward"
              disabled={!has_access}
              onClick={() => act('set_volume', { volume: 'min' })}
            />
            <Button
              color="transparent"
              icon="fast-forward"
              disabled={!has_access}
              onClick={() => act('set_volume', { volume: 'max' })}
            />
          </Box>
        </Box>
      </Stack.Item>
    </Stack>
  );
};

export const Jukebox = (props) => {
  const { act, data, config } = useBackend();

  const {
    active,
    track_selected,
    track_title,
    track_artist,
    track_cover,
    track_length,
    volume,
    is_emagged,
    cost_for_play,
    has_access,
    repeat,
    crossfade = true,
    random_mode,
    songs = [],
    song_groups = {},
    queued_tracks = [],
    favorite_tracks = [],
    playlists = {},
  } = data;

  // Получаем тему из конфигурации. Для будущих изменений, если найдется тот кто сделает нормальную ретротему для обычного джукбокса.
  const theme = config?.title?.toLowerCase() === 'jukebox' ? 'main' :
    config?.title?.toLowerCase() === 'handled jukebox' ? 'main' :
      'main';

  const [query, setQuery] = useSharedState('query', '');
  const [page, setPage] = useSharedState('page', 1);
  const [tab, setTab] = useSharedState('tab', 'tracks');
  const [inFavoritesMode, setinFavoritesMode] = useSharedState('inFavoritesMode', false);
  const [inputPage, setInputPage] = useSharedState('inputPage', page);
  const [playlist, setPlaylist] = useState('');
  const [showGroups, setShowGroups] = useSharedState('showGroups', true);
  const [selectedGroup, setSelectedGroup] = useSharedState('selectedGroup', '');

  const songsPerPage = 25;

  const normalizeTracks = (tracks) => Array.isArray(tracks)
    ? tracks.filter((track) => typeof track === 'string')
    : [];
  const songList = normalizeTracks(songs);
  const songGroupMap = song_groups
    && typeof song_groups === 'object'
    && !Array.isArray(song_groups)
    ? song_groups
    : {};
  const getSongGroup = (track) => songGroupMap[track] || 'Без группы';
  const groupNames = [...new Set(songList.map(getSongGroup))]
    .sort((a, b) => a.localeCompare(b, 'ru'));
  const favoriteTrackList = normalizeTracks(favorite_tracks);
  const playlistMap = playlists
    && typeof playlists === 'object'
    && !Array.isArray(playlists)
    ? playlists
    : {};
  const playlistNames = Object.keys(playlistMap);
  const isPlaylistMode = tab === 'playlist';
  const playlistTracks = normalizeTracks(playlistMap[playlist]);

  const baseTracks = isPlaylistMode
    ? [...playlistTracks].reverse()
    : (inFavoritesMode ? [...favoriteTrackList].reverse() : songList);

  const baseIndexByTrack = {};
  for (let idx = 0; idx < baseTracks.length; idx++) {
    baseIndexByTrack[baseTracks[idx]] = idx;
  }

  const filteredSongs = baseTracks.filter(name => (
    (!selectedGroup || getSongGroup(name) === selectedGroup)
    && (!query || name.toLowerCase().includes(query.toLowerCase()))
  ));

  const totalPages = Math.max(1, Math.ceil(filteredSongs.length / songsPerPage));
  const safePage = Math.max(1, Math.min(page, totalPages));
  const startIndex = (safePage - 1) * songsPerPage;
  const currentSongs = filteredSongs.slice(startIndex, startIndex + songsPerPage);

  const validQueuedTracks = Array.isArray(queued_tracks)
    ? queued_tracks.filter((track) => track && typeof track.name === 'string')
    : [];

  const truncate = (text, maxLength) => {
    return text.length > maxLength ? `${text.slice(0, maxLength)}...` : text;
  };

  const handlePageChange = () => {
    const targetPage = parseInt(inputPage, 10);
    if (!isNaN(targetPage) && targetPage >= 1 && targetPage <= totalPages) {
      setPage(targetPage);
    } else {
      setInputPage(page); // Reset to current page if invalid input
    }
  };

  const onChangePlaylist = () => {
    setTab('tracks');
    setPlaylist('');
    setPage(1);
    setInputPage(1);
  };

  return (
    <Window width={740} height={680} theme={theme}>
      <Window.Content scrollable>
        <Section title="Настройки" buttons={
          <Box>
            <Button
              content={repeat ? 'Повтор' : '1 Раз'}
              selected={repeat}
              disabled={!has_access}
              onClick={() => act('repeat')}
            />
            <Button
              content="Кроссфейд"
              icon={crossfade ? 'toggle-on' : 'toggle-off'}
              selected={crossfade}
              disabled={!has_access}
              tooltip={crossfade
                ? 'Следующий трек плавно накладывается на текущий'
                : 'Треки играют строго друг за другом'}
              onClick={() => act('toggle_crossfade')}
            />
            <Button
              icon={active ? 'pause' : 'play'}
              content={active ? 'Стоп' : 'Играть'}
              selected={active}
              disabled={!has_access}
              onClick={() => act('toggle')}
            />
          </Box>
        }>
          <JukeboxPlayer
            active={active}
            track_selected={track_selected}
            track_title={track_title}
            track_artist={track_artist}
            track_cover={track_cover}
            track_length={track_length}
            has_access={has_access}
            is_emagged={is_emagged}
            volume={volume}
            act={act}
          />
          <LabeledList>
            <LabeledList.Item label="Цена добавления в очередь">
              {has_access ? 'Бесплатно' : `${cost_for_play} CR`}
            </LabeledList.Item>
          </LabeledList>
          <Box mt={1}>
            <Stack align="center">
              <Stack.Item mr={1} mb={0.5}>
                <Box color="label">
                  Плейлист:
                </Box>
              </Stack.Item>
              <Stack.Item>
                <Dropdown
                  width="100%"
                  color="transparent"
                  selected={playlist}
                  displayText={playlist || 'Все треки'}
                  options={playlistNames}
                  onSelected={(name) => {
                    setPlaylist(name);
                    if (isPlaylistMode) {
                      setPage(1);
                      setInputPage(1);
                    }
                  }}
                />
              </Stack.Item>
              <Stack.Item grow />
              <Stack.Item ml={1}>
                <Button
                  color="transparent"
                  icon="plus"
                  tooltip="Добавить плейлист"
                  onClick={() => act('new_playlist')}
                />
              </Stack.Item>
              <Stack.Item ml={1}>
                <Button
                  color="transparent"
                  icon="pen"
                  disabled={!playlist}
                  tooltip="Изменить имя плейлиста"
                  onClick={() => {
                    act('change_playlist', { playlist, delete: false });
                    onChangePlaylist();
                  }}
                />
              </Stack.Item>
              <Stack.Item ml={1}>
                <Button
                  color="transparent"
                  icon="trash"
                  disabled={!playlist}
                  tooltip="Удалить плейлист"
                  onClick={() => {
                    act('change_playlist', { playlist, delete: true });
                    onChangePlaylist();
                  }}
                />
              </Stack.Item>
              <Stack.Item ml={1}>
                <Button
                  color="transparent"
                  icon="upload"
                  tooltip="Менеджмент плейлистов"
                  onClick={() => act('json', { playlist_mode: true, playlist })}
                />
              </Stack.Item>
            </Stack>
          </Box>
        </Section>


        <Tabs>
          <Tabs.Tab selected={tab === 'tracks'} onClick={() => setTab('tracks')}
            rightSlot={
              <Button
                icon={"star" + (inFavoritesMode ? "" : "-o")}
                color="transparent"
                selected={inFavoritesMode}
                onClick={() => setinFavoritesMode(!inFavoritesMode)}
                tooltip={`${inFavoritesMode ? "Показать все" : "Показать избранное"}`}
              />
            }>
            Треки
          </Tabs.Tab>
          <Tabs.Tab selected={tab === 'queue'} onClick={() => setTab('queue')}>
            Очередь
          </Tabs.Tab>
          {(isPlaylistMode || playlist) && (
            <Tabs.Tab
              selected={tab === 'playlist'}
              onClick={() => {
                setTab('playlist');
                setPage(1);
                setInputPage(1);
              }}>
              {playlist || "Плейлист"}
            </Tabs.Tab>
          )}
          <Stack.Item grow />
          {isPlaylistMode && (
            <Button
              icon={"square-plus"}
              color="transparent"
              onClick={() => act('playlist_to_queue', { playlist })}
              tooltip={"Добавить плейлист в очередь"}
            />
          )}
          <Button
            color="transparent"
            icon="upload"
            tooltip="Менеджмент избранного"
            onClick={() => act('json')}
          />
          <Button
            color="transparent"
            icon="shuffle"
            tooltip="Добавить случайную песню в очередь"
            onClick={() => {
              if (songList.length === 0) return;
              const randomSongName = songList[Math.floor(Math.random() * songList.length)];
              act('add_to_queue', { track: randomSongName, up: false });
            }}
          />
          <Button
            color="transparent"
            icon="trash"
            tooltip="Очистить очередь"
            disabled={!has_access}
            onClick={() => act('clear_queue')}
          />
        </Tabs>

        {(tab === 'tracks' || isPlaylistMode) && (
          <Section>
            <Stack align="flex-start">
              {showGroups && (
                <Stack.Item width={14} shrink={0}>
                  <Box bold mb={1}>Группы</Box>
                  <Tabs vertical>
                    <Tabs.Tab
                      selected={!selectedGroup}
                      onClick={() => {
                        setSelectedGroup('');
                        setPage(1);
                        setInputPage(1);
                      }}>
                      Всё
                    </Tabs.Tab>
                    {groupNames.map(group => (
                      <Tabs.Tab
                        key={group}
                        selected={selectedGroup === group}
                        onClick={() => {
                          setSelectedGroup(group);
                          setPage(1);
                          setInputPage(1);
                        }}>
                        <Box style={{ overflowWrap: 'anywhere' }}>
                          {group}
                        </Box>
                      </Tabs.Tab>
                    ))}
                  </Tabs>
                </Stack.Item>
              )}
              <Stack.Item grow minWidth={0}>
                <Stack mb={1}>
                  <Stack.Item>
                    <Button
                      icon={showGroups ? 'chevron-left' : 'chevron-right'}
                      content="Группы"
                      selected={showGroups}
                      tooltip={showGroups ? 'Скрыть группы' : 'Показать группы'}
                      onClick={() => setShowGroups(!showGroups)}
                    />
                  </Stack.Item>
                  <Stack.Item grow>
                    <Input
                      fluid
                      placeholder="Найти треки..."
                      value={query}
                      onInput={(e, value) => {
                        setQuery(value);
                        setPage(1);
                        setInputPage(1);
                      }}
                    />
                  </Stack.Item>
                </Stack>

                {currentSongs.length === 0 ? (
                  <Box textAlign="center" color="gray" mt={2}>
                    Нет треков
                  </Box>
                ) : (
                  currentSongs.map((track, i) => {
                    const isAvailable = songList.includes(track);
                    const isFavorite = favoriteTrackList.includes(track);
                    const inPlaylist = playlist && playlistTracks.includes(track);
                    const showIndexInput = isPlaylistMode || inFavoritesMode;
                    const onIndexChange = isPlaylistMode
                      ? (value) => act('set_playlist_index', { track, playlist, index: value })
                      : (value) => act('set_favorite_index', { track, index: value });
                    const baseIndex = baseIndexByTrack[track]+1;

                    let actions = null;
                    if (isPlaylistMode) {
                      actions = (
                        <>
                          <Button
                            icon="up-long"
                            tooltip="Переместить выше"
                            color="label"
                            onClick={() => act('move_playlist', { track, playlist, up: true })}
                            disabled={!has_access}
                          />
                          <Button
                            icon="down-long"
                            tooltip="Переместить ниже"
                            color="label"
                            onClick={() => act('move_playlist', { track, playlist, up: false })}
                            disabled={!has_access}
                          />
                          <Button
                            icon="trash"
                            color="bad"
                            tooltip="Удалить из плейлиста"
                            onClick={() => act('to_playlist', { track, playlist, remove: true })}
                          />
                        </>
                      );
                    } else {
                      actions = (
                        <>
                          <Button
                            icon={inPlaylist ? 'trash' : 'plus'}
                            color={inPlaylist ? 'bad' : 'label'}
                            disabled={!playlist}
                            tooltip={inPlaylist ? 'Удалить из плейлиста' : 'Добавить в текущий плейлист'}
                            onClick={() => act('to_playlist', { track, playlist, remove: inPlaylist })}
                          />

                          {inFavoritesMode && (
                            <>
                              <Button
                                icon="up-long"
                                color="green"
                                tooltip="Вверх в избранном"
                                onClick={() => act('move_favorite', { track, up: true })}
                              />
                              <Button
                                icon="down-long"
                                color="green"
                                tooltip="Вниз в избранном"
                                onClick={() => act('move_favorite', { track, up: false })}
                              />
                            </>
                          )}
                        </>
                      );
                    }

                    return (
                      <Stack key={track} mb={1} align="center">
                        {showIndexInput && (
                          <Stack.Item mr={1}>
                            <NumberInput
                              width="40px"
                              textAlign="center"
                              value={baseIndex}
                              showBar={false}
                              minValue={-1}
                              maxValue={baseTracks.length + 1}
                              onChange={(e, value) => onIndexChange(value)}
                            />
                          </Stack.Item>
                        )}
                        <Stack.Item grow minWidth={0}>
                          <Box
                            color={isAvailable ? "gray" : "red"}
                            style={{
                              overflowWrap: 'anywhere',
                              textDecoration: !isAvailable ? 'line-through' : undefined,
                            }}>
                            {truncate(track, 50)}
                          </Box>
                        </Stack.Item>
                        <Stack.Item>
                          {actions}
                          {isAvailable && (
                            <>
                              <Button
                                icon="up-long"
                                tooltip="В начало очереди"
                                onClick={() => act('add_to_queue', { track, up: true })}
                              />
                              <Button
                                icon="down-long"
                                tooltip="В конец очереди"
                                onClick={() => act('add_to_queue', { track, up: false })}
                              />
                            </>
                          )}
                          <Button
                            icon="star"
                            color="transparent"
                            selected={isFavorite}
                            onClick={() => act('toggle_favorite', { track })}
                          />
                        </Stack.Item>
                      </Stack>
                    );
                  })
                )}

                {totalPages > 1 && (
                  <Box textAlign="center" mt={2}>
                    <Button icon="chevron-left"
                      onClick={() => setPage(safePage - 1)}
                      disabled={safePage <= 1}
                    />
                    <Box inline ml={2} mr={2}>
                      Страница {safePage}/{totalPages}
                    </Box>
                    <Button icon="chevron-right"
                      onClick={() => setPage(safePage + 1)}
                      disabled={safePage >= totalPages}
                    />
                    <Box inline ml={2}>
                      <Button
                        content="Перейти к"
                        onClick={handlePageChange}
                      />
                      <Input
                        inline
                        width="50px"
                        textAlign="center"
                        value={inputPage}
                        onInput={(e, value) => setInputPage(value)}
                      />
                    </Box>
                  </Box>
                )}
              </Stack.Item>
            </Stack>
          </Section>
        )}

        {tab === 'queue' && (
          <Section>
            {validQueuedTracks.length === 0 ? (
              <Box textAlign="center" color="gray" mt={2}>
                Очередь пуста
              </Box>
            ) : (
              validQueuedTracks.map(track => (
                <Stack key={track.index} mb={1} align="center">
                  <Stack.Item grow>
                    <Box>{truncate(track.name, 50)}</Box>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="up-long"
                      tooltip="Переместить выше"
                      onClick={() => act('move_queue', { index: track.index, up: true })}
                      disabled={!has_access}
                    />
                    <Button
                      icon="down-long"
                      tooltip="Переместить ниже"
                      onClick={() => act('move_queue', { index: track.index, up: false })}
                      disabled={!has_access}
                    />
                    <Button
                      icon="trash"
                      tooltip="Удалить из очереди"
                      onClick={() => act('remove_from_queue', { index: track.index })}
                      disabled={!has_access}
                    />
                  </Stack.Item>
                </Stack>
              ))
            )}
          </Section>
        )}
      </Window.Content>
    </Window>
  );
};
