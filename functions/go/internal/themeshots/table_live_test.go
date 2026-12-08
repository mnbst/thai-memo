package themeshots

import (
	"context"
	"errors"
	"io"
	"os"
	"regexp"
	"strings"
	"testing"

	"cloud.google.com/go/storage"
)

// GCS 上の場面合致の表（scene_match_table.json）の版が、コードのショット
// （catalogVersion）と合うかを確かめる。合わない表は本番で使われず、選定が
// その場の計算で遅くなる（2026-12-07〜08 の prod で選定に 16 秒）。
// ショット（data.go・bldrama）を直したら、デプロイ前にこれを流す。
// 落ちたら cmd/scenetable で作り直して GCS に上げる（scripts/upload_corpus.sh）。
//
//	LIVE_SCENE_TABLE_TEST=1 go test -run TestSceneTableVersionLive -v ./internal/themeshots
//	LIVE_SCENE_TABLE_TEST=1 SCENE_TABLE_PROJECTS=thai-memo-prod go test -run TestSceneTableVersionLive -v ./internal/themeshots
//
// 認証は gcloud auth application-default login 済みであること。読むだけで書き込みはしない。
func TestSceneTableVersionLive(t *testing.T) {
	if os.Getenv("LIVE_SCENE_TABLE_TEST") != "1" {
		t.Skip("LIVE_SCENE_TABLE_TEST=1 のときだけ実行する")
	}
	projects := "thai-memo-67139,thai-memo-prod"
	if v := os.Getenv("SCENE_TABLE_PROJECTS"); v != "" {
		projects = v
	}

	ctx := context.Background()
	client, err := storage.NewClient(ctx)
	if err != nil {
		t.Fatalf("GCS クライアントの生成に失敗: %v", err)
	}
	defer client.Close()

	want := catalogVersion()
	for _, project := range strings.Split(projects, ",") {
		bucket := strings.TrimSpace(project) + "-uvm-data"
		got, err := remoteTableVersion(ctx, client, bucket)
		if err != nil {
			t.Errorf("gs://%s/%s: %v", bucket, MatchTableBlob, err)
			continue
		}
		if got != want {
			t.Errorf("gs://%s/%s の版 %s がコードのショットの版 %s と合わない（cmd/scenetable で作り直して上げる）",
				bucket, MatchTableBlob, got, want)
			continue
		}
		t.Logf("gs://%s/%s 版=%s 一致", bucket, MatchTableBlob, got)
	}
}

// tableVersionRe は表の先頭の "version" を取る。表は 20MB を超えるので先頭だけ読む
// （MatchTable の Version は最初のフィールドなので JSON の先頭に出る）。
var tableVersionRe = regexp.MustCompile(`"version"\s*:\s*"([^"]*)"`)

func remoteTableVersion(ctx context.Context, client *storage.Client, bucket string) (string, error) {
	r, err := client.Bucket(bucket).Object(MatchTableBlob).NewRangeReader(ctx, 0, 256)
	if err != nil {
		return "", err
	}
	defer r.Close()
	head, err := io.ReadAll(r)
	if err != nil {
		return "", err
	}
	m := tableVersionRe.FindSubmatch(head)
	if m == nil {
		return "", errVersionMissing
	}
	return string(m[1]), nil
}

var errVersionMissing = errors.New("先頭に version が無い")
