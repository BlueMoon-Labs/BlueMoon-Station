import { type RefObject, useEffect, useLayoutEffect, useRef, useState } from 'react';

import { useBackend } from '../backend';
import { Box, Button, Collapsible, Icon, Modal, NoticeBox, Section, Stack, TextArea, Tooltip } from '../components';
import { NtosWindow } from '../layouts';
import { PhotoActionMenu, PhotoGallery, PhotoGalleryPagination, PhotoTile } from './common/PhotoGallery';
import { type PhotoMedia, PhotoPreview } from './PhotoViewer';

type ByondFlag = boolean | 0 | 1;
type FollowNotification = 1 | 2 | 3;

type Post = {
  id: string;
  authorId: string;
  author: string;
  caption: string;
  nsfw: ByondFlag;
  likes: number;
  comments: number;
  avatar?: PhotoMedia | null;
  thumbnail?: string | null;
  thumbnailUrl?: string | null;
};

type Comment = {
  id: string;
  authorId: string;
  author: string;
  avatar?: PhotoMedia | null;
  text: string;
  likes: number;
  dislikes: number;
  vote: -1 | 0 | 1;
  ownComment: ByondFlag;
};

type Profile = {
  name: string;
  description: string;
  avatar?: PhotoMedia | null;
};

type FollowProfile = Pick<Profile, 'name' | 'avatar'> & {
  id: string;
  available: ByondFlag;
};

type SyndimaticWarning = {
  id: string;
  reason: string;
  date: string;
  issuedBy?: string | null;
  removedBy?: string | null;
  removedAt?: string | null;
};

type ModerationRequest =
  | { action: 'delete_post' | 'give_warning'; id: string }
  | { action: 'delete_comment'; id: string; comment: string }
  | { action: 'set_block'; id: string; kind: 'publish' | 'comment' };

type RequestModeration = (request: ModerationRequest) => void;

export type SyndimaticData = {
  view: 'feed' | 'gallery' | 'subscriptions' | 'profile' | 'post' | 'compose' | 'avatar' | 'blocks';
  canWrite: ByondFlag;
  canComment: ByondFlag;
  canSetNotifications: ByondFlag;
  notifications: ByondFlag;
  hideNsfw: ByondFlag;
  followNotifications?: ByondFlag;
  isAdmin: ByondFlag;
  hasAdminAccess: ByondFlag;
  ownPost?: ByondFlag;
  publishBlocked: ByondFlag;
  commentBlocked: ByondFlag;
  publishBlockReason?: string | null;
  commentBlockReason?: string | null;
  commentsDisabled?: ByondFlag;
  profileId?: string;
  viewerProfileId?: string | null;
  followedProfiles?: Record<string, FollowNotification> | null;
  followerCount?: number;
  followStrip?: FollowProfile[];
  followList?: FollowProfile[];
  followListOpen?: ByondFlag;
  profilePublishBlocked?: ByondFlag;
  profileCommentBlocked?: ByondFlag;
  profilePublishBlockReason?: string | null;
  profileCommentBlockReason?: string | null;
  profilePublishBlockKey?: string | null;
  profileCommentBlockKey?: string | null;
  profileWarnings?: SyndimaticWarning[] | null;
  administrationProfile?: ByondFlag;
  blocks?: { id: string; name: string }[];
  myProfile: ByondFlag;
  captionLimit: number;
  descriptionLimit: number;
  reasonLimit: number;
  posts?: Post[];
  feedIds?: string[];
  feedLimit: number;
  feedHasMore: ByondFlag;
  [key: `feedPhoto:${string}`]: PhotoMedia | null | undefined;
  [key: `feedPost:${string}`]: (Post & { liked: ByondFlag }) | null | undefined;
  post?: Post;
  liked?: ByondFlag;
  commentsOpen?: ByondFlag;
  comments?: Comment[];
  commentSerial: number;
  commentSort: 'oldest' | 'newest' | 'popular';
  profile?: Profile;
  ownProfile?: ByondFlag;
  editingProfile?: ByondFlag;
  photoLimit?: number;
  photoLimitOptions?: number[];
  canSetPhotoLimit?: ByondFlag;
  media?: PhotoMedia;
  draftId?: string;
  page: number;
  pages: number;
};

const multiline = { overflowWrap: 'anywhere', whiteSpace: 'pre-wrap' } as const;
const ellipsis = { overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' } as const;
const postPhotoWidth = 'min(100%, 82cqh)';
const adminAction = 'Административное действие';
const commentSortOptions = [
  { value: 'oldest', displayText: 'Сначала старые' },
  { value: 'newest', displayText: 'Сначала новые' },
  { value: 'popular', displayText: 'По лайкам' },
];

const publishBlockedMessage = (reason?: string | null) => reason
  ? `Вам заблокировано создание публикаций. Причина — ${reason}`
  : 'Вам заблокировано создание публикаций.';

const ModerationDialog = ({ request, onClose }: {
  request: ModerationRequest;
  onClose: () => void;
}) => {
  const { act, data } = useBackend<SyndimaticData>();
  const [reason, setReason] = useState('');
  const { action, ...params } = request;
  const warning = action === 'give_warning';
  const deleting = action === 'delete_post' || action === 'delete_comment';
  const title = {
    give_warning: 'Выдать предупреждение',
    delete_post: 'Удалить публикацию',
    delete_comment: 'Удалить комментарий',
    set_block: request.action === 'set_block' && request.kind === 'comment'
      ? 'Заблокировать комментарии' : 'Заблокировать профиль',
  }[action];

  return (
    <Modal
      width="min(30rem, 90vw)"
      role="dialog"
      aria-modal="true"
      aria-label={title}
      onKeyDown={(event) => {
        if (event.key === 'Escape') {
          onClose();
        }
      }}
    >
      <Section title={title}>
        {deleting && (
          <Box mb={1}>Если указать причину, автор получит предупреждение.</Box>
        )}
        <TextArea
          autoFocus
          dontUseTabForIndent
          fluid
          height={4}
          maxLength={data.reasonLimit}
          placeholder={warning ? 'Причина предупреждения' : 'Причина (необязательно)'}
          value={reason}
          onInput={(_, value) => setReason(value)}
        />
        <Box mt={1}>
          <Button
            color="bad"
            disabled={warning && !reason.trim()}
            onClick={() => {
              act(action, { ...params, reason, ...(action === 'set_block' && { blocked: 1 }) });
              onClose();
            }}
          >
            {warning ? 'Выдать' : deleting ? 'Удалить' : 'Заблокировать'}
          </Button>
          <Button onClick={onClose}>Отмена</Button>
        </Box>
      </Section>
    </Modal>
  );
};

const ProfileAvatar = ({ avatar, size }: { avatar?: PhotoMedia | null; size: number }) => (
  <Box
    aria-hidden="true"
    width={size}
    height={size}
    textAlign="center"
    style={{
      borderRadius: '50%',
      overflow: 'hidden',
      display: 'grid',
      gridTemplate: 'minmax(0, 1fr) / minmax(0, 1fr)',
      placeItems: 'center',
    }}
  >
    {avatar ? <PhotoPreview {...avatar} /> : (
      <Icon name="user-circle" style={{ fontSize: `${size - 0.25}rem`, margin: 0, minWidth: 0 }} />
    )}
  </Box>
);

const AuthorButton = ({ id, name, avatar, size = 4, disabled }: {
  id: string;
  name: string;
  avatar?: PhotoMedia | null;
  size?: number;
  disabled?: boolean;
}) => {
  const { act } = useBackend<SyndimaticData>();
  return (
    <Button
      compact
      color="transparent"
      px={0}
      maxWidth="100%"
      style={{ backgroundColor: 'transparent', color: 'inherit', whiteSpace: 'normal' }}
      role="button"
      disabled={disabled}
      aria-disabled={disabled}
      onClick={() => act('profile', { id })}
    >
      <Stack align="center">
        <Stack.Item shrink={0}>
          <ProfileAvatar avatar={avatar} size={size} />
        </Stack.Item>
        <Stack.Item bold style={{ overflowWrap: 'anywhere' }}>{name}</Stack.Item>
      </Stack>
    </Button>
  );
};

const FollowButton = ({ id, inFollowList = false }: { id: string; inFollowList?: boolean }) => {
  const { act, data } = useBackend<SyndimaticData>();
  const following = !!data.followedProfiles?.[id];
  if (!data.viewerProfileId || (data.viewerProfileId === id && !inFollowList)) {
    return null;
  }
  return (
    <Stack.Item shrink={0}>
      <Button
        icon={following ? 'user-minus' : 'user-plus'}
        disabled={!data.canWrite}
        role="button"
        aria-disabled={!data.canWrite}
        onClick={() => act('set_follow', { id, following: following ? 0 : 1 })}
      >
        {following ? 'Отписаться' : 'Подписаться'}
      </Button>
    </Stack.Item>
  );
};

const notificationStyle = (enabled: boolean) => ({
  icon: enabled ? 'bell' : 'bell-slash',
  color: enabled ? 'good' : 'bad',
});

const followNotificationStates = {
  1: { icon: 'bell-o', color: undefined, label: 'по общей настройке' },
  2: { ...notificationStyle(true), label: 'включены' },
  3: { ...notificationStyle(false), label: 'выключены' },
};

const FollowNotificationButton = ({ id, name }: { id: string; name: string }) => {
  const { act, data } = useBackend<SyndimaticData>();
  const mode = data.followedProfiles?.[id];
  if (!data.canSetNotifications || !mode) {
    return null;
  }
  const { icon, color, label } = followNotificationStates[mode];
  const description = `Уведомления от ${name} — ${label}`;
  return (
    <Stack.Item shrink={0} mr={0.5}>
      <Button
        icon={icon}
        color={color}
        tooltip={description}
        aria-label={description}
        role="button"
        onClick={() => act('cycle_follow_notification', { id })}
      />
    </Stack.Item>
  );
};

const PostAuthor = ({ authorId, author, avatar, nsfw }: Pick<Post, 'authorId' | 'author' | 'avatar' | 'nsfw'>) => (
  <Stack align="center" wrap="wrap">
    <Stack.Item minWidth={0}>
      <AuthorButton id={authorId} name={author} avatar={avatar} />
    </Stack.Item>
    <FollowButton id={authorId} />
    {!!nsfw && <Stack.Item color="#e06bbe" bold>NSFW</Stack.Item>}
  </Stack>
);

const PostLikeButton = ({ id, likes, liked }: { id: string; likes: number; liked?: ByondFlag }) => {
  const { act, data } = useBackend<SyndimaticData>();
  return (
    <Button
      icon="heart"
      selected={!!liked}
      disabled={!data.canWrite}
      role="button"
      aria-label={liked ? 'Убрать отметку «Нравится»' : 'Поставить отметку «Нравится»'}
      aria-pressed={!!liked}
      aria-disabled={!data.canWrite}
      onClick={() => act('like', { id, liked: liked ? 0 : 1 })}
    >
      Нравится · {likes}
    </Button>
  );
};

const useFeedTrigger = (
  scrollRef: RefObject<HTMLDivElement | null>,
  enabled: boolean,
  action: 'feed_photo' | 'feed_more',
  value: string | number,
) => {
  const { act } = useBackend<SyndimaticData>();
  const targetRef = useRef<HTMLDivElement>(null);
  const requestRef = useRef<(() => void) | null>(null);
  useEffect(() => {
    const target = targetRef.current;
    if (!enabled || !target) {
      return;
    }
    let pendingUntil = 0;
    const request = () => {
      const now = performance.now();
      if (now < pendingUntil) {
        return;
      }
      pendingUntil = now + 2000;
      act(action, action === 'feed_photo' ? { id: value } : { limit: value });
    };
    requestRef.current = request;
    const observer = new IntersectionObserver((entries) => {
      if (entries.some((entry) => entry.isIntersecting)) {
        request();
      }
    }, { root: scrollRef.current, rootMargin: '160px 0px' });
    observer.observe(target);
    return () => {
      observer.disconnect();
      requestRef.current = null;
    };
  }, [act, scrollRef, enabled, action, value]);
  return { targetRef, request: () => requestRef.current?.() };
};

const FeedPost = ({ post, scrollRef }: {
  post: Post & { liked: ByondFlag };
  scrollRef: RefObject<HTMLDivElement | null>;
}) => {
  const { act, data } = useBackend<SyndimaticData>();
  const { id, author, authorId, avatar, caption, comments, likes, liked } = post;
  const media = data[`feedPhoto:${id}`] ?? undefined;
  const { targetRef: photoRef, request: loadPhoto } = useFeedTrigger(scrollRef, media === undefined, 'feed_photo', id);

  return (
    <Box as="article" data-feed-post={id} mb={1} p={0.75} backgroundColor="rgba(0, 0, 0, 0.22)"
      style={{ border: '1px solid #ffffff24', borderRadius: '0.35rem' }}>
      <div ref={photoRef} style={{ width: postPhotoWidth, margin: '0.5rem auto' }}>
        {media === undefined ? (
          <Box
            backgroundColor="#111"
            style={{ aspectRatio: '1 / 1', display: 'grid', placeItems: 'center' }}
          >
            <Button icon="image" onClick={loadPhoto}>Загрузить фото</Button>
          </Box>
        ) : (
          <PhotoPreview {...media} />
        )}
      </div>
      <PostAuthor authorId={authorId} author={author} avatar={avatar} nsfw={post.nsfw} />
      {!!caption && <Box mt={0.5} style={multiline}>{caption}</Box>}
      <Stack align="center" wrap="wrap" mt={0.5}>
        <Stack.Item><PostLikeButton id={id} likes={likes} liked={liked} /></Stack.Item>
        <Stack.Item>
          <Button icon="comment" role="button" onClick={() => act('open_post', { id })}>
            Комментарии · {comments}
          </Button>
        </Stack.Item>
      </Stack>
    </Box>
  );
};

const PostFeed = ({ scrollRef }: { scrollRef: RefObject<HTMLDivElement | null> }) => {
  const { data } = useBackend<SyndimaticData>();
  const { feedHasMore, feedLimit, feedIds } = data;
  const { targetRef: moreRef, request: loadMore } = useFeedTrigger(scrollRef, !!feedHasMore, 'feed_more', feedLimit);

  if (!feedIds?.length) {
    return <NoticeBox>В ленте пока нет публикаций.</NoticeBox>;
  }
  return (
    <>
      {feedIds.map((id) => {
        const post = data[`feedPost:${id}`];
        return post ? <FeedPost key={id} post={post} scrollRef={scrollRef} /> : null;
      })}
      {!!feedHasMore && (
        <div ref={moreRef}>
          <Button fluid icon="chevron-down" onClick={loadMore}>Загрузить ещё</Button>
        </div>
      )}
    </>
  );
};

const PostGallery = () => {
  const { act, data } = useBackend<SyndimaticData>();
  const { page, pages, posts, view } = data;
  const showAuthor = view !== 'profile';
  if (!posts?.length) {
    return (
      <NoticeBox>
        {view === 'profile' && 'У персонажа пока нет публикаций.'}
        {view === 'gallery' && 'В ленте пока нет публикаций.'}
        {view === 'subscriptions' && 'У авторов из ваших подписок пока нет публикаций.'}
      </NoticeBox>
    );
  }
  return (
    <>
      <PhotoGallery columns={3}>
        {posts.map(({ id, author, avatar, caption, nsfw, thumbnail, thumbnailUrl, likes, comments }) => (
          <PhotoTile
            key={id}
            label={`${nsfw ? 'NSFW · ' : ''}${author}${caption ? ` · ${caption}` : ''} · Нравится: ${likes}, комментарии: ${comments}`}
            thumbnail={thumbnail}
            thumbnailUrl={thumbnailUrl}
            onClick={() => act('open_post', { id })}
            footer={
              <Stack align="center">
                {showAuthor && (
                  <Stack.Item shrink={0}><ProfileAvatar avatar={avatar} size={3} /></Stack.Item>
                )}
                <Stack.Item grow minWidth={0}>
                  {showAuthor && <Box bold style={ellipsis}>{author}</Box>}
                  {!!nsfw && <Box color="#e06bbe" bold>NSFW</Box>}
                  <Stack>
                    <Stack.Item><Icon name="heart" /> {likes}</Stack.Item>
                    <Stack.Item><Icon name="comment" /> {comments}</Stack.Item>
                  </Stack>
                </Stack.Item>
              </Stack>
            }
          />
        ))}
      </PhotoGallery>
      <PhotoGalleryPagination page={page} pages={pages} onPage={(page) => act('page', { page })} />
    </>
  );
};

const Subscriptions = () => {
  const { act, data } = useBackend<SyndimaticData>();
  const { followStrip, followList, followListOpen, page, pages } = data;
  const followNotifications = !!data.followNotifications;
  const notificationButton = !!data.canSetNotifications && (
    <Button
      {...notificationStyle(followNotifications)}
      tooltip={followNotifications ? 'Уведомления о подписках включены' : 'Уведомления о подписках выключены'}
      aria-label="Уведомления о подписках"
      aria-pressed={followNotifications}
      role="button"
      onClick={() => act('toggle_follow_notifications')}
    />
  );
  if (!followStrip?.length) {
    return (
      <Section title="Все подписки" buttons={notificationButton}>
        <NoticeBox>У вас пока нет подписок. Подписаться можно в чужом профиле или посте.</NoticeBox>
      </Section>
    );
  }
  const toggleLabel = followListOpen ? 'Скрыть список подписок' : 'Открыть все подписки';
  return (
    <>
      <Stack align="center" mb={1}>
        <Stack.Item grow minWidth={0}>
          <Box style={{ display: 'flex', gap: '0.5rem', overflowX: 'auto' }}>
            {followStrip.map(({ id, name, avatar, available }) => (
              <Button
                key={id}
                compact
                circular
                color="transparent"
                p={0}
                m={0}
                style={{ flexShrink: 0, backgroundColor: 'transparent', color: 'inherit' }}
                tooltip={name}
                aria-label={name}
                aria-disabled={!available}
                disabled={!available}
                role="button"
                onClick={() => act('profile', { id })}
              >
                <ProfileAvatar avatar={avatar} size={4} />
              </Button>
            ))}
          </Box>
        </Stack.Item>
        <Stack.Item shrink={0}>
          <Button
            icon={followListOpen ? 'chevron-down' : 'chevron-right'}
            tooltip={toggleLabel}
            aria-label={toggleLabel}
            aria-expanded={!!followListOpen}
            role="button"
            onClick={() => act('toggle_follow_list')}
          />
        </Stack.Item>
      </Stack>
      {followListOpen ? (
        <Section title="Все подписки" buttons={notificationButton}>
          <Stack vertical>
            {followList?.map(({ id, name, avatar, available }) => (
              <Stack.Item key={id}>
                <Stack align="center">
                  <Stack.Item grow minWidth={0}>
                    <AuthorButton id={id} name={name} avatar={avatar} disabled={!available} />
                  </Stack.Item>
                  <FollowNotificationButton id={id} name={name} />
                  <FollowButton id={id} inFollowList />
                </Stack>
              </Stack.Item>
            ))}
          </Stack>
          <PhotoGalleryPagination page={page} pages={pages} onPage={(page) => act('page', { page })} />
        </Section>
      ) : <PostGallery />}
    </>
  );
};

const CommentForm = ({ id }: { id: string }) => {
  const { act, data } = useBackend<SyndimaticData>();
  const [text, setText] = useState('');
  return (
    <Stack vertical>
      <Stack.Item>
        <TextArea
          dontUseTabForIndent
          fluid
          height={4}
          value={text}
          maxLength={data.captionLimit}
          placeholder="Ваш комментарий"
          onInput={(_, value) => setText(value)}
        />
      </Stack.Item>
      <Stack.Item>
        <Button
          icon="paper-plane"
          disabled={!text.trim()}
          onClick={() => act('comment', { id, text, commentSerial: data.commentSerial })}
        >
          Отправить
        </Button>
      </Stack.Item>
    </Stack>
  );
};

const Comments = ({ id, requestModeration }: { id: string; requestModeration: RequestModeration }) => {
  const { act, data } = useBackend<SyndimaticData>();
  const {
    canComment, canWrite, comments, commentSerial, commentSort, commentBlocked,
    commentBlockReason, commentsDisabled, isAdmin, page, pages,
  } = data;
  return (
    <Section
      title="Комментарии"
      buttons={(
        <select
          aria-label="Порядок комментариев"
          value={commentSort}
          onChange={(event) => act('sort_comments', { id, order: event.target.value })}
          style={{ font: 'inherit', colorScheme: 'dark' }}
        >
          {commentSortOptions.map(({ value, displayText }) => (
            <option key={value} value={value}>{displayText}</option>
          ))}
        </select>
      )}
    >
      {commentsDisabled ? (
        <NoticeBox>Автор закрыл комментарии к публикации.</NoticeBox>
      ) : commentBlocked ? (
        <NoticeBox>
          Вам заблокировано комментирование.
          {!!commentBlockReason && <Box mt={0.5} style={multiline}>{commentBlockReason}</Box>}
        </NoticeBox>
      ) : !!canComment && <CommentForm key={`${id}:${commentSerial}`} id={id} />}
      {comments?.length ? (
        <Stack vertical mt={1}>
          {comments.map(({ id: commentId, author, authorId, avatar, text, likes, dislikes, vote, ownComment }) => (
            <Stack.Item key={commentId}>
              <Stack align="center">
                <Stack.Item>
                  <AuthorButton id={authorId} name={author} avatar={avatar} size={3} />
                </Stack.Item>
                {!!isAdmin && (
                  <Stack.Item>
                    <Button
                      icon="trash"
                      color="bad"
                      tooltip={`${adminAction} — удалить комментарий`}
                      role="button"
                      aria-label="Удалить комментарий"
                      onClick={() => requestModeration({ action: 'delete_comment', id, comment: commentId })}
                    />
                  </Stack.Item>
                )}
              </Stack>
              <Box style={multiline}>{text}</Box>
              <Box mt={0.25}>
                {[
                  { value: 1, count: likes, icon: 'thumbs-up', color: 'good', label: 'Лайк комментарию' },
                  { value: -1, count: dislikes, icon: 'thumbs-down', color: 'bad', label: 'Дизлайк комментарию' },
                ].map(({ value, count, icon, color, label }) => {
                  const disabled = !canWrite || !!ownComment;
                  return (
                    <Tooltip key={value} content={ownComment ? 'Это ваш комментарий' : label}>
                      <span style={{ display: 'inline-block' }}>
                        <button
                          type="button"
                          aria-label={label}
                          aria-pressed={vote === value}
                          disabled={disabled}
                          onClick={() => act('vote_comment', { id, comment: commentId, vote: vote === value ? 0 : value })}
                          style={{
                            color: 'inherit',
                            font: 'inherit',
                            border: 0,
                            background: 'transparent',
                            opacity: disabled ? 0.6 : 1,
                            cursor: disabled ? 'default' : 'pointer',
                            pointerEvents: disabled ? 'none' : undefined,
                            padding: '0.15rem 0.5rem',
                          }}
                        >
                          <Icon name={icon} color={vote === value ? color : undefined} mr={0.4} />
                          {count}
                        </button>
                      </span>
                    </Tooltip>
                  );
                })}
              </Box>
            </Stack.Item>
          ))}
        </Stack>
      ) : (
        <Box mt={1} color="label">Комментариев пока нет.</Box>
      )}
      <PhotoGalleryPagination page={page} pages={pages} onPage={(page) => act('page', { page })} />
    </Section>
  );
};

const PostPage = ({ post, requestModeration }: { post: Post; requestModeration: RequestModeration }) => {
  const { act, data } = useBackend<SyndimaticData>();
  const { commentsOpen, commentsDisabled, isAdmin, ownPost, liked, media } = data;
  const { id, authorId, author, avatar, caption, likes, comments } = post;
  return (
    <>
      <Section>
        <Box mx="auto" width={postPhotoWidth}>
          <PhotoPreview {...media} />
          <Stack align="center" mt={0.5}>
            <Stack.Item grow minWidth={0}>
              <PostAuthor authorId={authorId} author={author} avatar={avatar} nsfw={post.nsfw} />
            </Stack.Item>
            <Stack.Item shrink={0}>
              {isAdmin ? (
                <Button
                  icon="trash"
                  color="bad"
                  tooltip={`${adminAction} — удалить публикацию`}
                  role="button"
                  aria-label="Удалить публикацию"
                  onClick={() => requestModeration({ action: 'delete_post', id })}
                />
              ) : !!ownPost && (
                <Button.Confirm
                  icon="trash"
                  tooltip="Удалить публикацию"
                  role="button"
                  aria-label="Удалить публикацию"
                  confirmContent="Удалить?"
                  onClick={() => act('delete_post', { id })}
                />
              )}
              <Button icon="arrow-left" onClick={() => act('back')}>Назад</Button>
            </Stack.Item>
          </Stack>
        </Box>
        {!!caption && <Box my={1} style={multiline}>{caption}</Box>}
        <Stack mt={1} wrap="wrap">
          <Stack.Item>
            <PostLikeButton id={id} likes={likes} liked={liked} />
          </Stack.Item>
          <Stack.Item>
            <Button
              icon="comment"
              selected={!!commentsOpen}
              role="button"
              aria-expanded={!!commentsOpen}
              onClick={() => act('show_comments', { id })}
            >
              Комментарии · {comments}
            </Button>
          </Stack.Item>
          {!!ownPost && (
            <Stack.Item>
              <Button
                icon={commentsDisabled ? 'unlock' : 'lock'}
                onClick={() => act('set_comments', { id, disabled: commentsDisabled ? 0 : 1 })}
              >
                {commentsDisabled ? 'Открыть комментарии' : 'Закрыть комментарии'}
              </Button>
            </Stack.Item>
          )}
        </Stack>
      </Section>
      {!!commentsOpen && <Comments id={id} requestModeration={requestModeration} />}
    </>
  );
};

const EditProfile = ({ profile }: { profile: Profile }) => {
  const { act, data } = useBackend<SyndimaticData>();
  const [description, setDescription] = useState(profile.description);
  return (
    <Section title="Описание профиля">
      <TextArea
        dontUseTabForIndent
        fluid
        height={5}
        value={description}
        maxLength={data.descriptionLimit}
        placeholder="Описание"
        onInput={(_, value) => setDescription(value)}
      />
      <Box mt={1}>
        <Button icon="check" color="good" onClick={() => act('save_profile', { description })}>
          Сохранить
        </Button>
        <Button onClick={() => act('back')}>Отмена</Button>
      </Box>
    </Section>
  );
};

const ProfilePage = ({ profile, requestModeration }: { profile: Profile; requestModeration: RequestModeration }) => {
  const { act, data } = useBackend<SyndimaticData>();
  const {
    administrationProfile, ownProfile, canWrite, editingProfile, isAdmin, profileId, followerCount,
    profilePublishBlocked, profilePublishBlockReason, profilePublishBlockKey,
    profileCommentBlocked, profileCommentBlockReason, profileCommentBlockKey,
    profileWarnings, photoLimit, photoLimitOptions, canSetPhotoLimit,
  } = data;
  return (
    <>
      <Section>
        <Stack align="center">
          <Stack.Item width={6}>
            {profile.avatar ? (
              <PhotoPreview {...profile.avatar} />
            ) : (
              <Box textAlign="center" color="label">
                <Icon name="user-circle" size={4} />
              </Box>
            )}
          </Stack.Item>
          <Stack.Item grow>
            <Stack align="center" wrap="wrap">
              <Stack.Item minWidth={0}>
                <Box bold fontSize={1.25} style={multiline}>{profile.name}</Box>
              </Stack.Item>
              {!administrationProfile && profileId && <FollowButton id={profileId} />}
            </Stack>
            {!administrationProfile && <Box mt={0.5} color="label">Подписчики: {followerCount ?? 0}</Box>}
            {!!profile.description && <Box mt={0.5} style={multiline}>{profile.description}</Box>}
            {!!ownProfile && !!canWrite && !editingProfile && (
              <Box mt={1}>
                <PhotoActionMenu
                  icon="image"
                  label="Сменить фото"
                  options={[
                    { label: 'Из ПДА', icon: 'images', onSelect: () => act('pick_avatar') },
                    { label: 'По URL', icon: 'link', onSelect: () => act('pick_avatar_url') },
                  ]}
                />
                <Button icon="pen" onClick={() => act('edit_profile')}>Изменить описание</Button>
              </Box>
            )}
            {!!ownProfile && !administrationProfile && !editingProfile && photoLimitOptions && (
              <Box mt={1}>
                <Tooltip content="Общий для всех персонажей. При следующей публикации самые старые фото сверх лимита удалятся.">
                  <label style={{ display: 'inline-flex', alignItems: 'center', gap: '0.5rem' }}>
                    Лимит фотографий
                    <select
                      value={photoLimit}
                      disabled={!canSetPhotoLimit}
                      onChange={(event) => act('set_photo_limit', { limit: Number(event.target.value) })}
                      style={{ font: 'inherit', colorScheme: 'dark' }}
                    >
                      {photoLimitOptions.map((limit) => <option key={limit} value={limit}>{limit}</option>)}
                    </select>
                  </label>
                </Tooltip>
              </Box>
            )}
            {!!isAdmin && !!administrationProfile && (
              <Box mt={1}>
                <Button icon="ban" onClick={() => act('blocks')}>Заблокированные профили</Button>
              </Box>
            )}
          </Stack.Item>
        </Stack>
      </Section>
      {!!isAdmin && !administrationProfile && profileId && (
        <Section title="Модерация профиля">
          <Button icon="exclamation-triangle" onClick={() => requestModeration({ action: 'give_warning', id: profileId })}>
            Выдать предупреждение
          </Button>
          {([
            { kind: 'publish', blocked: profilePublishBlocked, label: 'профиль' },
            { kind: 'comment', blocked: profileCommentBlocked, label: 'комментарии' },
          ] as const).map(({ kind, blocked, label }) => blocked ? (
            <Button.Confirm
              key={kind}
              icon="unlock"
              color="good"
              content={kind === 'publish' ? 'Разблокировать профиль' : 'Разрешить комментарии'}
              confirmContent="Подтвердить"
              onClick={() => act('set_block', { id: profileId, kind, blocked: 0 })}
            />
          ) : (
            <Button
              key={kind}
              icon="ban"
              color="bad"
              onClick={() => requestModeration({ action: 'set_block', id: profileId, kind })}
            >
              Заблокировать {label}
            </Button>
          ))}
        </Section>
      )}
      {!!profileCommentBlocked && (
        <NoticeBox>
          Комментирование заблокировано.
          {!!isAdmin && !!profileCommentBlockKey && <Box mt={0.5}>Заблокировал {profileCommentBlockKey}</Box>}
          {!!profileCommentBlockReason && <Box mt={0.5} style={multiline}>{profileCommentBlockReason}</Box>}
        </NoticeBox>
      )}
      {profileWarnings && profileWarnings.length > 0 && (
        <Collapsible title={`Предупреждения (${profileWarnings.length})`}>
          {profileWarnings.map(({ id, date, reason, issuedBy, removedBy, removedAt }) => (
            <Stack key={id} align="baseline" mb={0.25}>
              <Stack.Item grow minWidth={0} style={multiline}>
                <Box as="span" color="label" style={{ whiteSpace: 'nowrap' }}>{date}</Box>
                {' · '}
                {isAdmin && removedAt ? <s>{reason}</s> : reason}
                {!!isAdmin && !!issuedBy && <Box as="span" color="label">{' · Выдал '}{issuedBy}</Box>}
                {!!isAdmin && !!removedAt && (
                  <Box as="span" color="label">{' · Удалено · '}{removedBy}{' · '}{removedAt}</Box>
                )}
              </Stack.Item>
              {!!isAdmin && !removedAt && profileId && (
                <Stack.Item shrink={0}>
                  <Button.Confirm
                    compact
                    icon="trash"
                    color="bad"
                    role="button"
                    aria-label="Удалить предупреждение"
                    tooltip="Удалить предупреждение"
                    confirmContent="Удалить?"
                    onClick={() => act('remove_warning', { id: profileId, warning: id })}
                  />
                </Stack.Item>
              )}
            </Stack>
          ))}
        </Collapsible>
      )}
      {editingProfile ? (
        <EditProfile profile={profile} />
      ) : !administrationProfile && (
        <Section title="Публикации">
          {profilePublishBlocked ? (
            <NoticeBox>
              Профиль заблокирован.
              {!!isAdmin && !!profilePublishBlockKey && <Box mt={0.5}>Заблокировал {profilePublishBlockKey}</Box>}
              {!!profilePublishBlockReason && <Box mt={0.5} style={multiline}>{profilePublishBlockReason}</Box>}
            </NoticeBox>
          ) : <PostGallery />}
        </Section>
      )}
    </>
  );
};

const PhotoDraft = ({ id, avatar }: { id: string; avatar: boolean }) => {
  const { act, data } = useBackend<SyndimaticData>();
  const [caption, setCaption] = useState('');
  const [nsfw, setNsfw] = useState(false);
  return (
    <Section
      title={avatar ? 'Фото профиля' : 'Новая публикация'}
      buttons={<Button icon="times" onClick={() => act('back')}>Отмена</Button>}
    >
      <Box mx="auto" mb={1} style={{ maxWidth: avatar ? '12rem' : '20rem' }}>
        <PhotoPreview {...data.media} />
      </Box>
      {!avatar && (
        <>
          <TextArea
            dontUseTabForIndent
            fluid
            height={4}
            maxLength={data.captionLimit}
            placeholder="Подпись к фотографии"
            value={caption}
            onInput={(_, value) => setCaption(value)}
          />
          <Button.Checkbox
            mt={1}
            checked={nsfw}
            role="checkbox"
            aria-checked={nsfw}
            onClick={() => setNsfw(!nsfw)}
            tooltip="Публикация для взрослых: уведомление будет розовым, а пост можно скрыть фильтром NSFW."
          >
            Контент для взрослых (NSFW)
          </Button.Checkbox>
        </>
      )}
      <Box mt={1}>
        {avatar ? (
          <Button icon="check" color="good" onClick={() => act('save_avatar', { id })}>
            Сохранить фото
          </Button>
        ) : (
          <Button
            icon="paper-plane"
            color="good"
            disabled={!!data.publishBlocked}
            tooltip={data.publishBlocked ? publishBlockedMessage(data.publishBlockReason) : undefined}
            onClick={() => act('publish', { id, caption, nsfw: Number(nsfw) })}
          >
            Опубликовать
          </Button>
        )}
      </Box>
    </Section>
  );
};

const NotificationOptions = () => {
  const { act, data } = useBackend<SyndimaticData>();
  const [open, setOpen] = useState(false);
  const optionsRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!open) {
      return;
    }
    const dismissOutside = (event: PointerEvent) => {
      if (!optionsRef.current?.contains(event.target as Node)) {
        setOpen(false);
      }
    };
    const dismissOnEscape = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setOpen(false);
        optionsRef.current?.querySelector<HTMLElement>('[aria-expanded]')?.focus();
      }
    };
    document.addEventListener('pointerdown', dismissOutside);
    document.addEventListener('keydown', dismissOnEscape);
    return () => {
      document.removeEventListener('pointerdown', dismissOutside);
      document.removeEventListener('keydown', dismissOnEscape);
    };
  }, [open]);

  if (!data.canSetNotifications) {
    return null;
  }
  return (
    <div ref={optionsRef} style={{ display: 'inline-block', marginRight: '0.2rem' }}>
      <Button
        {...notificationStyle(!!data.notifications)}
        tooltip={data.notifications ? 'Уведомления включены' : 'Уведомления выключены'}
        role="button"
        aria-label="Настроить уведомления о новых публикациях"
        aria-expanded={open}
        onClick={() => setOpen(!open)}
      />
      {open && (
        <Box
          role="group"
          aria-label="Уведомления"
          position="absolute"
          right={0.75}
          top="100%"
          width="16rem"
          maxWidth="calc(100% - 1.5rem)"
          p={0.5}
          backgroundColor="#1c2531"
          style={{ boxSizing: 'border-box', zIndex: 5, borderRadius: '0.35rem', boxShadow: '0 0.25rem 0.75rem #0008' }}
        >
          {[
            { enabled: 1, permanent: 0, label: 'Включить на эту смену' },
            { enabled: 0, permanent: 0, label: 'Выключить на эту смену' },
            { enabled: 1, permanent: 1, label: 'Включить постоянно' },
            { enabled: 0, permanent: 1, label: 'Выключить постоянно' },
          ].map(({ enabled, permanent, label }) => (
            <Button
              key={label}
              fluid
              role="button"
              style={{ whiteSpace: 'normal' }}
              onClick={(event) => {
                act('notifications', { enabled, permanent });
                setOpen(false);
                if (event.type === 'keydown' || event.detail === 0) {
                  optionsRef.current?.querySelector<HTMLElement>('[aria-expanded]')?.focus();
                }
              }}
            >
              {label}
            </Button>
          ))}
        </Box>
      )}
    </div>
  );
};

export const NtosSyndimatic = () => {
  const { act, data } = useBackend<SyndimaticData>();
  const {
    blocks, canWrite, draftId, hasAdminAccess, isAdmin, myProfile, ownProfile,
    post, profile, profileId, publishBlocked, publishBlockReason, view,
  } = data;
  const [moderation, setModeration] = useState<ModerationRequest | null>(null);
  const scrollRef = useRef<HTMLDivElement>(null);
  const feedPosition = useRef({ id: '', offset: 0, scrollTop: 0 });
  const viewedPostId = view === 'post' ? post?.id : undefined;
  const viewedProfileId = view === 'profile' ? profileId : undefined;
  const administrationLabel = isAdmin ? 'Выйти из профиля администрации' : 'Войти в профиль администрации';

  useEffect(() => {
    setModeration(null);
  }, [isAdmin, viewedPostId, viewedProfileId]);

  const rememberFeedPosition = () => {
    const content = scrollRef.current;
    if (view !== 'feed' || !content) {
      return;
    }
    const viewport = content.getBoundingClientRect();
    for (const card of content.querySelectorAll<HTMLElement>('[data-feed-post]')) {
      const rect = card.getBoundingClientRect();
      if (rect.bottom > viewport.top && rect.top < viewport.bottom) {
        const scale = viewport.width / content.offsetWidth || 1;
        feedPosition.current = {
          id: card.dataset.feedPost || '',
          offset: (viewport.top - rect.top) / scale,
          scrollTop: content.scrollTop,
        };
        return;
      }
    }
    feedPosition.current = { id: '', offset: 0, scrollTop: content.scrollTop };
  };

  useLayoutEffect(() => {
    const content = scrollRef.current;
    if (content) {
      if (view === 'feed') {
        const { id, offset, scrollTop } = feedPosition.current;
        const card = id && content.querySelector(`[data-feed-post="${CSS.escape(id)}"]`);
        const viewport = content.getBoundingClientRect();
        const scale = viewport.width / content.offsetWidth || 1;
        content.scrollTop = card
          ? content.scrollTop + (card.getBoundingClientRect().top - viewport.top) / scale + offset
          : scrollTop;
      } else {
        content.scrollTop = 0;
      }
    }
  }, [view, viewedPostId]);

  return (
    <NtosWindow title="Syndimatic" width={630} height={800}>
      <NtosWindow.Content fitted>
        <Stack
          vertical
          fill
          onClickCapture={rememberFeedPosition}
          onKeyDownCapture={(event) => {
            if (event.key === 'Enter' || event.key === ' ') {
              rememberFeedPosition();
            }
          }}
        >
          <Stack.Item position="relative" px={0.75} pt={0.75} pb={0.5}>
            <Stack wrap="wrap" align="center">
              <Stack.Item grow>
                <Button
                  icon="stream"
                  selected={view === 'feed'}
                  role="button"
                  aria-pressed={view === 'feed'}
                  onClick={() => act('feed')}
                >
                  Лента
                </Button>
                <Button
                  icon="images"
                  selected={view === 'gallery'}
                  role="button"
                  aria-pressed={view === 'gallery'}
                  onClick={() => act('gallery')}
                >
                  Галерея
                </Button>
                {!isAdmin && (
                  <Button
                    icon="user-friends"
                    selected={view === 'subscriptions'}
                    role="button"
                    aria-pressed={view === 'subscriptions'}
                    onClick={() => act('subscriptions')}
                  >
                    Подписки
                  </Button>
                )}
                <Button
                  icon="user"
                  selected={view === 'profile' && !!ownProfile}
                  role="button"
                  aria-pressed={view === 'profile' && !!ownProfile}
                  aria-disabled={!myProfile}
                  disabled={!myProfile}
                  tooltip={!myProfile ? 'Профиль появится после первой публикации, комментария или отметки «Нравится».' : undefined}
                  onClick={() => act('profile')}
                >
                  {isAdmin ? 'Профиль администрации' : 'Мой профиль'}
                </Button>
              </Stack.Item>
              <Stack.Item>
                {!!hasAdminAccess && (
                  <Button
                    icon={isAdmin ? 'sign-out-alt' : 'shield-alt'}
                    selected={!!isAdmin}
                    role="button"
                    aria-label={administrationLabel}
                    tooltip={administrationLabel}
                    onClick={() => act('toggle_administration')}
                  />
                )}
                {!isAdmin && (
                  <>
                    <NotificationOptions />
                    <Button
                      icon="plus"
                      color="good"
                      disabled={!canWrite || !!publishBlocked}
                      tooltip={publishBlocked ? publishBlockedMessage(publishBlockReason) : undefined}
                      onClick={() => act('pick_post')}
                    >
                      Новый пост
                    </Button>
                  </>
                )}
              </Stack.Item>
            </Stack>
            {['feed', 'gallery', 'subscriptions', 'profile'].includes(view) && (
              <Button.Checkbox
                mt={0.5}
                checked={!!data.hideNsfw}
                role="checkbox"
                aria-checked={!!data.hideNsfw}
                tooltip="Скрывать публикации с отметкой NSFW в ленте, галерее, подписках и профилях."
                onClick={() => act('toggle_nsfw')}
              >
                Скрывать NSFW
              </Button.Checkbox>
            )}
          </Stack.Item>
          <Stack.Item grow minHeight={0} style={{ containerType: 'size' }}>
            <Section
              fill
              scrollable
              scrollableRef={scrollRef}
            >
              {view === 'feed' && <PostFeed scrollRef={scrollRef} />}
              {view === 'gallery' && <PostGallery />}
              {view === 'subscriptions' && <Subscriptions />}
              {view === 'blocks' && !!isAdmin && (
                <Section title="Заблокированные профили">
                  {blocks?.length ? blocks.map(({ id, name }) => (
                    <Button
                      key={id}
                      icon="user"
                      color="bad"
                      content={name}
                      tooltip={`${adminAction} — открыть заблокированный профиль`}
                      onClick={() => act('profile', { id })}
                    />
                  )) : <NoticeBox>Активных блокировок нет.</NoticeBox>}
                </Section>
              )}
              {view === 'profile' && profile && (
                <ProfilePage key={profileId} profile={profile} requestModeration={setModeration} />
              )}
              {view === 'post' && post && (
                <PostPage key={post.id} post={post} requestModeration={setModeration} />
              )}
              {(view === 'compose' || view === 'avatar') && draftId && (
                <PhotoDraft key={draftId} id={draftId} avatar={view === 'avatar'} />
              )}
            </Section>
          </Stack.Item>
        </Stack>
        {!!isAdmin && moderation && (
          <ModerationDialog request={moderation} onClose={() => setModeration(null)} />
        )}
      </NtosWindow.Content>
    </NtosWindow>
  );
};
