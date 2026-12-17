package poolreview

import (
	"context"

	"cloud.google.com/go/firestore"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// FixedTexts は確認待ちの記録から、確認で直した後の本文を引く（sentence.FixedTexts）。
type FixedTexts struct{}

// FixedText は thaiText を直して OK にした本文を返す。直した記録が無ければ ""。
//
// 例文は free・premium とも premium のプールから出すので、premium の記録だけを見る。
func (FixedTexts) FixedText(
	ctx context.Context, db *firestore.Client, l lang.Lang, thaiText string,
) (string, error) {
	snap, err := db.Collection(Collection).Doc(ID("premium", l, thaiText)).Get(ctx)
	if status.Code(err) == codes.NotFound {
		return "", nil
	}
	if err != nil {
		return "", err
	}
	return fixedText(snap.Data()), nil
}

func fixedText(data map[string]any) string {
	if st, _ := data["status"].(string); st != StatusApproved {
		return ""
	}
	fixed, _ := data["sentence_fixed"].(map[string]any)
	text, _ := fixed["thai_text"].(string)
	return text
}
