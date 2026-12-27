--スクラップ・ハンター
-- 效果：
-- 1回合1次，可以选择这张卡以外的自己场上表侧表示存在的1只名字带有「废铁」的怪兽破坏，从自己卡组把1只调整送去墓地。
function c55624610.initial_effect(c)
	-- 1回合1次，可以选择这张卡以外的自己场上表侧表示存在的1只名字带有「废铁」的怪兽破坏，从自己卡组把1只调整送去墓地。（注意：destg的chkc分支漏写自身排除，详见第23行）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(55624610,0))  --"破坏并送墓"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c55624610.destg)
	e1:SetOperation(c55624610.desop)
	c:RegisterEffect(e1)
end
-- 过滤函数：判断卡片是否为表侧表示且卡名带有「废铁」（0x24）字段的怪兽
function c55624610.desfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x24)
end
-- 过滤函数：判断卡片是否为调整怪兽且可以送去墓地
function c55624610.sfilter(c)
	return c:IsType(TYPE_TUNER) and c:IsAbleToGrave()
end
-- 效果e1的发动条件与对象选择函数（存在缺陷：if chkc分支漏写chkc~=e:GetHandler()，详见第23行）
function c55624610.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真缺陷 / YGO304】对象转移校验分支缺少自身排除（漏写 and chkc~=e:GetHandler()），与同函数Duel.IsExistingTarget/SelectTarget排除自身不一致；当被暗迁士等转移对象效果连锁时，本卡自身可能被误判为合法转移目标，违背卡文「这张卡以外」的要求。应补上 and chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c55624610.desfilter(chkc) end
	-- 发动时点检查：判断自己场上是否存在除自身以外满足desfilter条件的可选对象怪兽
	if chk==0 then return Duel.IsExistingTarget(c55624610.desfilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
		-- 同时判断自己卡组是否存在可送去墓地的调整怪兽
		and Duel.IsExistingMatchingCard(c55624610.sfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向自己提示选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从自己怪兽区选择1只除自身以外表侧表示的「废铁」怪兽作为破坏对象
	local g=Duel.SelectTarget(tp,c55624610.desfilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 登记破坏操作信息：预计破坏所选的1只对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记送去墓地操作信息：预计从自己卡组把1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- 效果e1的处理函数：破坏对象怪兽并从卡组把1只调整送去墓地
function c55624610.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁作为对象的怪兽
	local tc=Duel.GetFirstTarget()
	-- 若对象怪兽仍为表侧表示且与本效果有关联，则将其以效果破坏；若破坏成功则执行后续处理
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		-- 向自己提示选择要送去墓地的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 从自己卡组选择1只满足sfilter条件的调整怪兽
		local sg=Duel.SelectMatchingCard(tp,c55624610.sfilter,tp,LOCATION_DECK,0,1,1,nil)
		-- 将选择的调整怪兽以效果送去墓地
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
end
