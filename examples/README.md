# 사용 예시 / Usage examples

## 1. Claude Code에서 말로 요청하기 (권장)

| 하고 싶은 일 | 이렇게 말하세요 |
|---|---|
| 새 이미지 생성 | `봄 느낌의 꽃집 일러스트 만들어줘` |
| 비율·용도 지정 | `블로그 썸네일용 16:9 이미지, 노트북과 커피, 글자 없이` |
| 글자가 들어간 이미지 | `"OPEN SALE" 문구가 크게 들어간 포스터 만들어줘` |
| 편집 (일부만 변경) | `images/flower-shop.png 에서 하늘만 노을로 바꿔줘` |
| 배경 제거 | `images/product.png 배경을 투명하게 만들어줘` |
| 스타일 참고 | `images/ref.png 스타일을 참고해서 새 캐릭터 그려줘` |
| 웹사이트 + 이미지 | `베이커리 소개 웹페이지 만들어줘. 히어로 이미지와 메뉴 사진 3장도 생성해서 넣어줘` |
| 여러 장 | `앱 아이콘 후보 3가지 만들어줘` |

생성된 파일은 **현재 프로젝트의 `images/` 폴더**에 저장됩니다. 같은 이름의 파일이 이미 있으면 `-v2`, `-v3`를 붙여 저장합니다.

## 2. generate.py 직접 실행

### Windows (PowerShell)
```powershell
$gen = "$env:USERPROFILE\.claude\skills\chatgpt-imagegen\scripts\generate.py"

# 환경 점검
python $gen --check

# 생성
python $gen --prompt "Website hero: minimalist workspace with a coffee cup and a plant, wide 16:9, soft pastel, empty space on the left for a headline, flat illustration, no text" --name hero.png

# 편집
python $gen --prompt "Change only: evening setting with warm lamp light. Keep composition unchanged." --name hero-evening.png --edit images\hero.png

# Next.js / Vite 같은 public 폴더에 저장
python $gen --prompt "..." --name hero.png --project public
```

### macOS (Terminal)
```bash
GEN=~/.claude/skills/chatgpt-imagegen/scripts/generate.py

python3 $GEN --check
python3 $GEN --prompt "Website hero: minimalist workspace ..., no text" --name hero.png
python3 $GEN --prompt "Change only: evening setting with warm lamp light." --name hero-evening.png --edit images/hero.png
python3 $GEN --prompt "..." --name hero.png --project public
```

출력 예:
```
OK: C:\work\bakery\images\hero.png (1672x941, 2280180 bytes)
```

## 3. 웹사이트에 적용하는 방법
```html
<section class="hero">
  <img src="images/hero.png" alt="커피와 화분이 놓인 미니멀한 작업 공간" width="1672" height="941">
</section>
<img src="images/feature-1.png" alt="..." loading="lazy">
```
```css
.hero { background: url('../images/hero.png') center / cover no-repeat; }
```

## 4. 좋은 프롬프트 공식
```
[용도] Website hero image / Blog thumbnail / App icon
[대상] a ceramic coffee mug on a wooden table
[스타일] flat illustration / photorealistic / 3D render / watercolor
[구도] wide 16:9, subject on the right, empty space on the left
[조명·색감] soft morning light, warm pastel palette
[글자] Text (verbatim): "OPEN SALE"   ← 필요할 때만
[제외] no watermark, no logos, no extra text
```
편집할 때는 **"Change only X. Keep everything else unchanged."** 형식이 가장 안정적입니다.
