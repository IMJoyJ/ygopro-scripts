--D.D.デストロイヤー
-- 效果：
-- 场上存在的这张卡从游戏中除外时，可以选择对方场上表侧表示存在的1张卡破坏。
function c44792253.initial_effect(c)
	-- 场上存在的这张卡从游戏中除外时，可以选择对方场上表侧表示存在的1张卡破坏。[真实缺陷-YGO402] e1 的注册代码中漏写了 e1:SetCategory(CATEGORY_DESTROY)（仅在 destg 的 SetOperationInfo 中设置了破坏分类），导致依赖 Effect.IsHasCategory 等效果分类检查的功能或 AI 无法识别 e1 为破坏效果。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(44792253,0))  --"对方场上表侧表示存在的1张卡破坏"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_REMOVE)
	e1:SetCondition(c44792253.descon)
	e1:SetTarget(c44792253.destg)
	e1:SetOperation(c44792253.desop)
	c:RegisterEffect(e1)
end
-- 定义①效果的发动条件函数：检查这张卡从场上被除外后是否处于表侧表示状态。
function c44792253.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsFaceup() and e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 定义①效果的对象过滤函数：检查对方场上的卡片是否为表侧表示。
function c44792253.filter(c)
	return c:IsFaceup()
end
-- 定义①效果的对象选择与合法性检查函数：校验转移对象、检查对方场上是否存在表侧表示卡并让玩家选择1张作为破坏对象。
function c44792253.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and c44792253.filter(chkc) end
	-- 发动前检查对方场上是否存在至少1张满足条件的表侧表示卡片。
	if chk==0 then return Duel.IsExistingTarget(c44792253.filter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向玩家发出提示信息：请选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从对方场上选择1张表侧表示卡片并设为当前连锁的效果对象。
	local g=Duel.SelectTarget(tp,c44792253.filter,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：分类为破坏，目标为所选的1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 定义①效果的处理函数：若对象卡片仍与本效果相关联，则以效果原因将其破坏。
function c44792253.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个效果对象卡片。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- [真实缺陷-YGO402] 以效果原因破坏对象卡片 tc。但所属效果 e1 在 initial_effect 中漏写了 SetCategory(CATEGORY_DESTROY)，会导致基于效果分类检测的机制（如反破坏/效果分类检索/AI）无法识别此效果包含破坏操作。应在 e1 注册时补充 e1:SetCategory(CATEGORY_DESTROY)。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
