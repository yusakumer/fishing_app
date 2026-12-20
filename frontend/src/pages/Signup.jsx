import { useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'

// 新規登録画面
// POST /users に送る。成功なら201、失敗なら422とエラーの一覧が返ってくる
// エラーメッセージは今は英語(Railsの日本語化をまだしていないため)
//
// TODO(あとで直す)
// - 都道府県をここに直書きしている。Railsから取ってくるAPIを作りたい
// - useState が項目の数だけ並んでいるので、まとめられないか考える

// 都道府県の一覧
// 本当はRailsから取ってきたほうがいいけど、とりあえず直接書いた
// idはseeds.rbで入れた順番(北海道が1)になっている前提
const prefectures = [
  '北海道', '青森県', '岩手県', '宮城県', '秋田県', '山形県', '福島県',
  '茨城県', '栃木県', '群馬県', '埼玉県', '千葉県', '東京都', '神奈川県',
  '新潟県', '富山県', '石川県', '福井県', '山梨県', '長野県', '岐阜県',
  '静岡県', '愛知県', '三重県', '滋賀県', '京都府', '大阪府', '兵庫県',
  '奈良県', '和歌山県', '鳥取県', '島根県', '岡山県', '広島県', '山口県',
  '徳島県', '香川県', '愛媛県', '高知県', '福岡県', '佐賀県', '長崎県',
  '熊本県', '大分県', '宮崎県', '鹿児島県', '沖縄県',
]

function Signup() {
  const [name, setName] = useState('')
  const [email, setEmail] = useState('')
  const [prefectureId, setPrefectureId] = useState('')
  const [password, setPassword] = useState('')
  const [passwordConfirmation, setPasswordConfirmation] = useState('')
  // Railsから返ってきたエラー(配列)
  const [errors, setErrors] = useState([])

  const navigate = useNavigate()

  const handleSubmit = async (e) => {
    e.preventDefault()
    setErrors([])

    try {
      const res = await fetch('/users', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          user: {
            name: name,
            email: email,
            prefecture_id: prefectureId,
            password: password,
            password_confirmation: passwordConfirmation,
          },
        }),
        credentials: 'include',
      })

      const data = await res.json()
      console.log(data) // デバッグ用

      if (res.status === 201) {
        // 登録するとそのままログイン状態になるのでホームへ
        navigate('/home')
      } else {
        // 422のときは message にエラーの配列が入っている
        setErrors(data.message)
      }
    } catch (err) {
      console.log(err)
      setErrors(['サーバーにつながりませんでした。'])
    }
  }

  return (
    <div className="page">
      <div className="header">
        <div className="logo-row">
          {/* 魚のマーク(ログイン画面と同じ) */}
          <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="#FFFFFF" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round">
            <path d="M3 12c3-4 7-5 11-3l4-3v12l-4-3c-4 2-8 1-11-3z" />
            <circle cx="14.5" cy="11" r="0.8" fill="#FFFFFF" />
          </svg>
          <div className="small-title">FISHING LOG</div>
        </div>
        <h1>アカウントを作成</h1>
        <p className="header-text">釣果を記録・共有するために登録しましょう</p>
      </div>

      <form className="card" onSubmit={handleSubmit}>
        {/* エラーがあるときだけ表示 */}
        {errors.length > 0 && (
          <div className="error-box">
            入力内容に{errors.length}件の誤りがあります。
            <ul>
              {errors.map((message, index) => (
                <li key={index}>{message}</li>
              ))}
            </ul>
          </div>
        )}

        <div className="field">
          <label htmlFor="name">ニックネーム <span className="required">必須</span></label>
          <input
            id="name"
            type="text"
            placeholder="例:海辺のたろう"
            value={name}
            onChange={(e) => setName(e.target.value)}
            className="input"
          />
        </div>

        <div className="field">
          <label htmlFor="email">メールアドレス <span className="required">必須</span></label>
          <input
            id="email"
            type="email"
            placeholder="example@mail.com"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            className="input"
          />
        </div>

        <div className="field">
          <label htmlFor="pref">よく釣りをする都道府県 <span className="required">必須</span></label>
          <select
            id="pref"
            value={prefectureId}
            onChange={(e) => setPrefectureId(e.target.value)}
            className="input"
          >
            <option value="">選択してください</option>
            {prefectures.map((pref, index) => (
              <option key={pref} value={index + 1}>{pref}</option>
            ))}
          </select>
        </div>

        <div className="field">
          <label htmlFor="password">パスワード <span className="required">必須</span></label>
          <input
            id="password"
            type="password"
            placeholder="6文字以上"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            className="input"
          />
          <div className="hint">6文字以上で入力してください</div>
        </div>

        <div className="field">
          <label htmlFor="password2">パスワード(確認) <span className="required">必須</span></label>
          <input
            id="password2"
            type="password"
            placeholder="もう一度入力"
            value={passwordConfirmation}
            onChange={(e) => setPasswordConfirmation(e.target.value)}
            className="input"
          />
        </div>

        <button type="submit" className="main-button">登録する</button>
      </form>

      <div className="bottom-area-row">
        <span className="gray-text">すでにアカウントをお持ちの方は</span>
        <Link to="/login" className="text-link">ログイン</Link>
      </div>
    </div>
  )
}

export default Signup
