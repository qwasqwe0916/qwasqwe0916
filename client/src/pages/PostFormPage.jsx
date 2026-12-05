import { useEffect, useState } from 'react';
import { Link, useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { api } from '../lib/api';
import { useOptions } from '../lib/useOptions';
import { todayString } from '../lib/format';
import PostSkillPicker from '../components/PostSkillPicker';

const EMPTY = { categoryId: '', title: '', content: '', recruitCount: 1, deadline: '', isAnonymous: false, skills: [], contactLink: '' };

// 게시글 작성(/posts/new) · 수정(/posts/:id/edit)
export default function PostFormPage() {
  const { id } = useParams();
  const isEdit = Boolean(id);
  const [searchParams] = useSearchParams();
  const roomParam = searchParams.get('room');
  const categories = useOptions('/api/categories');
  const skillOptions = useOptions('/api/skills');
  const navigate = useNavigate();

  const [form, setForm] = useState(EMPTY);
  const [room, setRoom] = useState(null); // 방 글이면 { roomId, name, maxTeamSize }
  const [loadedId, setLoadedId] = useState(null);
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);

  // 새 글을 방에 쓰는 경우 방 정보를 불러온다
  useEffect(() => {
    if (isEdit || !roomParam) return;
    let cancelled = false;
    api
      .get(`/api/rooms/${roomParam}`)
      .then((r) => !cancelled && setRoom({ roomId: r.roomId, name: r.name, maxTeamSize: r.maxTeamSize }))
      .catch((err) => !cancelled && setError(err.message));
    return () => {
      cancelled = true;
    };
  }, [isEdit, roomParam]);

  // 수정 화면이면 기존 내용을 불러온다
  useEffect(() => {
    if (!isEdit) return;
    let cancelled = false;
    api
      .get(`/api/posts/${id}`)
      .then((post) => {
        if (cancelled) return;
        if (!post.isMine) {
          setError('작성자만 수정할 수 있습니다.');
        } else {
          setForm({
            categoryId: String(post.category.categoryId),
            title: post.title,
            content: post.content,
            recruitCount: post.recruitCount,
            deadline: post.deadline ?? '',
            isAnonymous: post.isAnonymous,
            contactLink: post.contactLink ?? '',
            skills: post.skills.map(({ skillId, isRequired }) => ({ skillId, isRequired })),
          });
          setRoom(post.room);
        }
        setLoadedId(id);
      })
      .catch((err) => {
        if (cancelled) return;
        setError(err.message);
        setLoadedId(id);
      });
    return () => {
      cancelled = true;
    };
  }, [id, isEdit]);

  const update = (field) => (e) => setForm({ ...form, [field]: e.target.value });
  // 방 글은 카테고리 기본값이 "팀 프로젝트"
  const teamProjectId = categories.find((c) => c.name === '팀 프로젝트')?.categoryId;
  const categoryId = form.categoryId || (room && teamProjectId ? String(teamProjectId) : '');
  const maxRecruit = room?.maxTeamSize ? room.maxTeamSize - 1 : 100;

  async function handleSubmit(e) {
    e.preventDefault();
    setError('');
    if (!room && !categoryId) return setError('카테고리를 선택해 주세요.');
    if (!form.title.trim()) return setError('제목을 입력해 주세요.');
    if (!form.content.trim()) return setError('내용을 입력해 주세요.');

    if (Number(form.recruitCount) > maxRecruit) {
      return setError(`이 방의 팀 최대 인원은 ${room.maxTeamSize}명(작성자 포함)이라 모집 인원은 ${maxRecruit}명까지 가능합니다.`);
    }
    const body = {
      ...form,
      categoryId: Number(categoryId),
      recruitCount: Number(form.recruitCount),
      isAnonymous: room ? false : form.isAnonymous,
      ...(!isEdit && room && { roomId: room.roomId }),
    };
    setBusy(true);
    try {
      const saved = isEdit ? await api.put(`/api/posts/${id}`, body) : await api.post('/api/posts', body);
      navigate(`/posts/${saved.postId}`, { replace: true });
    } catch (err) {
      setError(err.message);
      setBusy(false);
    }
  }

  if (isEdit && loadedId !== id) return <p className="muted center">불러오는 중…</p>;
  if (isEdit && !form.title && error) {
    return (
      <div className="card narrow">
        <p className="error">{error}</p>
        <Link to="/">목록으로</Link>
      </div>
    );
  }

  return (
    <div className="card form-card">
      <h1>{isEdit ? '게시글 수정' : '모집 글쓰기'}</h1>
      {room && (
        <p className="notice small">
          <strong>{room.name}</strong> 방에 올리는 글입니다. 방 참여자에게만 보이며, 카테고리는 "팀 프로젝트"로 정해지고
          익명으로 쓸 수 없습니다.
          {room.maxTeamSize && ` 팀 최대 인원이 ${room.maxTeamSize}명(작성자 포함)이라 모집 인원은 ${maxRecruit}명까지 가능합니다.`}
        </p>
      )}
      <form onSubmit={handleSubmit} className="form">
        {/* 방 글은 카테고리가 "팀 프로젝트"로 고정되어 선택칸을 보여주지 않는다 */}
        {!room && (
          <label>
            <span>
              카테고리 <span className="required">*</span>
            </span>
            <select value={categoryId} onChange={update('categoryId')} required>
              <option value="">선택해 주세요</option>
              {categories.map((c) => (
                <option key={c.categoryId} value={c.categoryId}>
                  {c.name}
                </option>
              ))}
            </select>
          </label>
        )}
        <label>
          <span>
            제목 <span className="required">*</span>
          </span>
          <input value={form.title} onChange={update('title')} maxLength={100} required />
        </label>
        <div className="field-row">
          <label>
            <span>
              모집 인원 <span className="required">*</span>
            </span>
            <input type="number" min={1} max={maxRecruit} value={form.recruitCount} onChange={update('recruitCount')} required />
          </label>
          <label>
            마감일
            {/* 새 글은 지난 날짜를 고를 수 없게 한다 (서버에서도 검사) */}
            <input type="date" value={form.deadline} min={isEdit ? undefined : todayString()} onChange={update('deadline')} />
          </label>
        </div>
        <label>
          <span>
            내용 <span className="required">*</span>
          </span>
          <textarea
            value={form.content}
            onChange={update('content')}
            maxLength={5000}
            rows={10}
            placeholder="프로젝트 소개, 모집 역할, 진행 방식 등을 적어 주세요."
            required
          />
        </label>
        <div className="field">
          필요한 기술 스택
          <PostSkillPicker skills={skillOptions} value={form.skills} onChange={(skills) => setForm({ ...form, skills })} />
        </div>
        <label>
          팀 연락 링크 <span className="muted small">(선택)</span>
          <input
            value={form.contactLink}
            onChange={update('contactLink')}
            maxLength={255}
            placeholder="https://open.kakao.com/o/... 또는 https://discord.gg/..."
          />
          <span className="muted small hint-text">
            카카오톡 오픈채팅이나 디스코드 초대 링크를 넣어 두면, 팀이 구성된 뒤 팀원에게만 공개되어 팀원 간 연락이 훨씬
            원활해집니다. 안전을 위해 이 두 가지 링크만 넣을 수 있습니다.
          </span>
        </label>
        {!room && (
          <label className="checkbox">
            <input
              type="checkbox"
              checked={form.isAnonymous}
              onChange={(e) => setForm({ ...form, isAnonymous: e.target.checked })}
            />
            익명으로 올리기
            <span className="muted small">(이름 대신 "익명"으로 표시되며, 학과는 공개됩니다)</span>
          </label>
        )}
        <div className="actions">
          <button type="submit" disabled={busy}>
            {busy ? '저장 중…' : isEdit ? '저장하기' : '등록하기'}
          </button>
          <button type="button" className="secondary" onClick={() => navigate(-1)} disabled={busy}>
            취소
          </button>
        </div>
      </form>
      {error && <p className="error">{error}</p>}
    </div>
  );
}
