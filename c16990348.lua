--猛進する剣闘獣
-- 效果：
-- ①：以最多有自己场上的「剑斗兽」怪兽种类数量的场上的表侧表示的卡为对象才能发动。那些卡破坏。
function c16990348.initial_effect(c)
	-- ①：以最多有自己场上的「剑斗兽」怪兽种类数量的场上的表侧表示的卡为对象才能发动。那些卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c16990348.target)
	e1:SetOperation(c16990348.activate)
	c:RegisterEffect(e1)
end
-- 过滤自己场上的「剑斗兽」怪兽：表侧表示且卡名含有「剑斗兽」
function c16990348.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1019)
end
-- ①效果的 target：校验对象转移合法性，检查自己场上有「剑斗兽」怪兽且场上存在可取对象的表侧表示卡，并按种类数选择最多等量对象
function c16990348.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移（chkc）校验：检查候选卡在场上且表侧表示。【脚本缺陷/YGO304】：此处漏写了自身排除 chkc~=e:GetHandler()，与下方 chk==0 的 Duel.IsExistingTarget 和 Duel.SelectTarget（均排除了 e:GetHandler()）不一致；在暗迁士等转移对象效果介入时，可能错误放行将对象转移至正在发动的本卡自身，应补为 chkc:IsOnField() and chkc:IsFaceup() and chkc~=e:GetHandler()。
	if chkc then return chkc:IsOnField() and chkc:IsFaceup() end
	-- 发动时校验：检查自己怪兽区至少存在1只表侧表示的「剑斗兽」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c16990348.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查双方场上除本卡自身外是否至少存在1张可成为对象的表侧表示卡
		and Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 获取自己怪兽区所有表侧表示的「剑斗兽」怪兽卡片组
	local g=Duel.GetMatchingGroup(c16990348.cfilter,tp,LOCATION_MZONE,0,nil)
	local ct=g:GetClassCount(Card.GetCode)
	-- 向自己发送选择要破坏的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己在双方场上除本卡自身外选择1张至「剑斗兽」怪兽卡名种类数量的表侧表示卡作为对象
	local sg=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,e:GetHandler())
	-- 设置当前连锁的破坏操作信息（对象为所选卡组，数量为实际所选数量）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ①效果处理：筛出仍与本效果关联的对象卡并破坏
function c16990348.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的全部对象卡，并过滤出仍与本效果关联的卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 以效果破坏过滤后的对象卡片组
	Duel.Destroy(g,REASON_EFFECT)
end
