import { useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'

// ログイン画面
// POST /users/sign_in にメールとパスワードを送る
// 成功するとRailsがJWTをCookieに入れてくれるので、こっちで保存しなくていい
//
// TODO(あとで直す)
// - 魚のSVGを Login と Signup にコピペしているので、共通のコンポーネントにしたい
// - console.log が残っている
// - ゲストログインはRails側がまだないので alert だけ

function Login() {
  // 入力した値を覚えておくための変数
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  // エラーメッセージ(空ならエラーなし)
  const [error, setError] = useState('')

  const navigate = useNavigate()

  // ログインボタンを押したときの処理
  const handleSubmit = async (e) => {
    e.preventDefault() // これがないと画面がリロードされてしまう
    setError('')

    // 空のままだとダメ
    if (email === '' || password === '') {
      setError('メールアドレスとパスワードを入力してください。')
      return
    }

    try {
      const res = await fetch('/users/sign_in', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        // Deviseは user: { ... } の形で送らないといけない
        body: JSON.stringify({
          user: {
            email: email,
            password: password,
          },
        }),
        credentials: 'include', // Cookie(JWT)を受け取るために必要
      })

      console.log(res.status) // デバッグ用

      if (res.ok) {
        // ログイン成功したらホームへ
        navigate('/home')
      } else {
        setError('メールアドレスまたはパスワードが正しくありません。')
        setPassword('') // パスワードは消しておく
      }
    } catch (err) {
      console.log(err)
      setError('サーバーにつながりませんでした。')
    }
  }

  // ゲストログイン(まだRails側を作っていない)
  const handleGuestLogin = () => {
    alert('ゲストログインはまだ作っていません')
  }

  return (
    <div className="page">
      <div className="header">
        {/* 魚のマーク */}
        <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#FFFFFF" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round">
          <path d="M3 12c3-4 7-5 11-3l4-3v12l-4-3c-4 2-8 1-11-3z" />
          <circle cx="14.5" cy="11" r="0.8" fill="#FFFFFF" />
        </svg>
        <div className="small-title">FISHING LOG</div>
        <h1>釣果を記録して、<br />次の一匹につなげよう</h1>
      </div>

      <form className="card" onSubmit={handleSubmit}>
        <h2>ログイン</h2>

        {/* エラーがあるときだけ表示 */}
        {error !== '' && <div className="error-box">{error}</div>}

        <div className="field">
          <label htmlFor="email">メールアドレス</label>
          <input
            id="email"
            type="email"
            placeholder="example@mail.com"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            className={error !== '' ? 'input input-error' : 'input'}
          />
        </div>

        <div className="field">
          <label htmlFor="password">パスワード</label>
          <input
            id="password"
            type="password"
            placeholder="6文字以上"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            className={error !== '' ? 'input input-error' : 'input'}
          />
        </div>

        {/* パスワード再設定画面はまだない */}
        <a href="#" className="forgot-link">パスワードを忘れた方</a>

        <button type="submit" className="main-button">ログイン</button>
      </form>

      <div className="bottom-area">
        <div className="gray-text">アカウントをお持ちでない方</div>
        <Link to="/signup" className="sub-button">新規登録はこちら</Link>

        <div className="or-line">
          <span>または</span>
        </div>

        <button type="button" className="guest-button" onClick={handleGuestLogin}>
          ゲストとしてお試しログイン
        </button>
        <div className="note-text">登録なしで機能を試せます(データは定期的にリセット)</div>
      </div>
    </div>
  )
}

export default Login
