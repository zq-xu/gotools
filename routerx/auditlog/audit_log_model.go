package auditlog

import (
	"strconv"

	"github.com/gin-gonic/gin"

	"github.com/zq-xu/gotools/routerx/auth"
	"github.com/zq-xu/gotools/storex"
)

const (
	ModelAuditLogTableName = "audit_logs"
)

type ModelAuditLog struct {
	storex.Model `json:",inline"`

	UserID    int64
	UserName  string
	UserAlias string

	ClientIP   string
	Url        string
	Method     string
	Body       string `gorm:"type:text"`
	Message    string
	StatusCode int
}

func init() {
	storex.RegisterTable(&ModelAuditLog{})
}

func (al *ModelAuditLog) TableName() string {
	return ModelAuditLogTableName
}

// NewModelAuditLog builds the log row for the current request. The operator is
// taken from the auth middleware claims, which are still available after
// ctx.Next(); unauthenticated requests (login, health checks) leave them empty.
func NewModelAuditLog(ctx *gin.Context, reqBody []byte, msg []byte) *ModelAuditLog {
	idInt64, _ := strconv.ParseInt(ctx.GetString(auth.AuthAccountIDToken), 10, 64)

	return &ModelAuditLog{
		Model:      storex.GenerateModel(),
		UserID:     idInt64,
		UserName:   ctx.GetString(auth.AuthAccountNameToken),
		UserAlias:  ctx.GetString(auth.AuthAccountUsernameToken),
		Method:     ctx.Request.Method,
		Url:        ctx.Request.URL.Path,
		ClientIP:   ctx.ClientIP(),
		StatusCode: ctx.Writer.Status(),
		Body:       string(reqBody),
		Message:    string(msg),
	}
}
