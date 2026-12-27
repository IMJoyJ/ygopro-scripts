--拒神ドゥータン
-- 效果：
-- 光属性怪兽＋场上·墓地以外的怪兽×2
-- ①：融合召唤的这张卡不会被战斗破坏。
-- ②：原本卡名和对方的场上·墓地的怪兽相同的怪兽在自己的场上·墓地其中每种之内都不存在的场合，自己场上的怪兽不会被效果破坏。
-- ③：把原本卡名和对方的场上·墓地的怪兽相同的1只怪兽从手卡·卡组·额外卡组送去墓地，以对方的场上·墓地1只怪兽为对象才能发动。那只怪兽除外。
local s,id,o=GetID()
-- 初始化卡片效果：设置融合召唤手续与苏生限制，并注册①②③三个效果
function s.initial_effect(c)
	-- 定义融合召唤手续：光属性怪兽＋场上·墓地以外的怪兽×2（允许代替融合素材）
	aux.AddFusionProcFunFun(c,aux.FilterBoolFunction(Card.IsFusionAttribute,ATTRIBUTE_LIGHT),aux.FilterBoolFunction(aux.NOT(Card.IsLocation),LOCATION_ONFIELD+LOCATION_GRAVE),2,true)
	c:EnableReviveLimit()
	-- ①：融合召唤的这张卡不会被战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetCondition(s.indcon)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ②：原本卡名和对方的场上·墓地的怪兽相同的怪兽在自己的场上·墓地其中每种之内都不存在的场合，自己场上的怪兽不会被效果破坏。（注：绑定的条件函数 s.indcon2 存在 YGO315 缺陷，详见第48-49行）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e2:SetCondition(s.indcon2)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ③：把原本卡名和对方的场上·墓地的怪兽相同的1只怪兽从手卡·卡组·额外卡组送去墓地，以对方的场上·墓地1只怪兽为对象才能发动。那只怪兽除外。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"除外"
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(s.rmcost)
	e3:SetTarget(s.rmtg)
	e3:SetOperation(s.rmop)
	c:RegisterEffect(e3)
end
-- ①效果的条件函数：检查这张卡是否以融合召唤的方式特殊召唤出场
function s.indcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- ②效果用的自己侧过滤函数：判断自己场上·墓地某张表侧/公开卡的原本卡名是否与对方场上·墓地怪兽相同
function s.cfilter(c,tp)
	-- 要求卡片非里侧（IsFaceupEx），且对方场上·墓地存在原本卡名相同的怪兽
	return c:IsFaceupEx() and Duel.IsExistingMatchingCard(s.codefilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,nil,c:GetOriginalCode())
end
-- 原本卡名匹配过滤函数：判断对方怪兽区·墓地是否存在公开且原本卡名等于 code 的怪兽
function s.codefilter(c,code)
	return c:IsFaceupEx() and c:IsType(TYPE_MONSTER) and c:GetOriginalCode()==code
end
-- 【脚本缺陷(YGO315)】e2 是永续全场效果（EFFECT_TYPE_FIELD），ocgcore(effect.cpp:126)仅传入1个参数(e)，此处形参 tp 恒为 nil；应去掉多余形参并改用 local tp=e:GetHandlerPlayer()
function s.indcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷(YGO315)】因形参 tp 恒为 nil，Duel.IsExistingMatchingCard 的 lua_tointeger 会将其转为 0，导致无论哪位玩家控制本卡都会错误检查玩家0的场上·墓地并对比玩家1；应先取得 local tp=e:GetHandlerPlayer() 再判断
	return not Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil,tp)
end
-- ③效果的代价过滤函数：手卡·卡组·额外卡组中原本卡名与对方场上·墓地怪兽相同且可作代价送墓的怪兽
function s.cfilter1(c,tp)
	-- 判定卡片是怪兽且对方怪兽区·墓地存在与其原本卡名相同的公开怪兽
	return c:IsType(TYPE_MONSTER) and Duel.IsExistingMatchingCard(s.codefilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,nil,c:GetOriginalCode())
		and c:IsAbleToGraveAsCost()
end
-- ③效果的发动代价函数：检查并选择1只符合条件的怪兽从手卡·卡组·额外卡组送去墓地
function s.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查手卡·卡组·额外卡组是否至少存在1只符合 cfilter1 的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA,0,1,nil,tp) end
	-- 向自己发送选择提示信息「请选择要送去墓地的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从手卡·卡组·额外卡组选择1只符合 cfilter1 条件的怪兽
	local g=Duel.SelectMatchingCard(tp,s.cfilter1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,tp)
	-- 将所选怪兽以代价原因（REASON_COST）送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ③效果的目标过滤函数：须为可被除外的怪兽
function s.rmfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- ③效果的对象校验与选取函数：优先从对方场上选取可除外的怪兽，不足则取墓地（注：if chkc 校验分支漏写了 chkc:IsType(TYPE_MONSTER)，转移对象时可能放行对方场上·墓地的非怪兽卡）
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
	-- 发动前检查对方怪兽区或墓地是否至少存在1只可成为对象且满足 rmfilter 的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.rmfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,nil) end
	-- 向自己发送选择提示信息「请选择要除外的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 优先从对方怪兽区、否则从对方墓地选择1只符合 rmfilter 的怪兽作为连锁对象
	local g=aux.SelectTargetFromFieldFirst(tp,s.rmfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,1,nil)
	-- 申报效果操作信息：预计除外所选的1只对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- ③效果的处理函数：若对象仍与本效果相关联，则将其表侧除外
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1个对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以效果原因表侧表示（POS_FACEUP）除外
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
