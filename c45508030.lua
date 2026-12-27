--憑依共鳴
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以场上1只表侧表示怪兽为对象才能发动。属性和那只怪兽相同的1只「灵使」怪兽或「凭依装着」怪兽从自己的手卡·卡组·墓地表侧攻击表示或里侧守备表示特殊召唤。那之后，可以把作为对象的怪兽变成里侧守备表示。
-- ②：把墓地的这张卡除外，以自己场上1只怪兽为对象才能发动。那只怪兽的表示形式变更。
local s,id,o=GetID()
-- 初始化「凭依共鸣」：注册通常魔法发动效果e1（特召「灵使」/「凭依装着」并可选将对象盖放）和墓地起动效果e2（除外自身变更自己怪兽表示形式）
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：以场上1只表侧表示怪兽为对象才能发动。属性和那只怪兽相同的1只「灵使」怪兽或「凭依装着」怪兽从自己的手卡·卡组·墓地表侧攻击表示或里侧守备表示特殊召唤。那之后，可以把作为对象的怪兽变成里侧守备表示。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己场上1只怪兽为对象才能发动。那只怪兽的表示形式变更。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"改变表示形式"
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价：将墓地的这张卡表侧除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.postg)
	e2:SetOperation(s.posop)
	c:RegisterEffect(e2)
end
-- 定义①效果的对象过滤函数：场上表侧表示且己方手卡·卡组·墓地存在与其同属性的可特召「灵使」或「凭依装着」怪兽
function s.filter1(c,e,tp)
	-- 检查目标是否为表侧表示，并确认己方手卡·卡组·墓地存在至少1只满足 s.filter2 的怪兽
	return c:IsFaceup() and Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,nil,c,e,tp)
end
-- 定义①效果的特召过滤函数：属于「灵使」(0xbf)或「凭依装着」(0x10c0)字段的怪兽，与对象属性相同且能以表侧攻击或里侧守备表示特殊召唤
function s.filter2(c,tc,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)
		and c:IsSetCard(0x10c0,0xbf)
		and c:IsAttribute(tc:GetAttribute())
end
-- 定义①效果的发动检查与取对象函数：同时处理暗迁士等对象转移校验（已限定LOCATION_MZONE与表侧）及发动前合法性检查
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsFaceup() and chkc:IsLocation(LOCATION_MZONE) and s.filter1(chkc,e,tp) end
	-- 检查发动合法性（chk==0）：确认自己怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并确认双方怪兽区至少存在1只满足 s.filter1 的可取对象怪兽
		and Duel.IsExistingTarget(s.filter1,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,e,tp) end
	-- 向己方发送选择提示：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从双方怪兽区选择1只满足 s.filter1 的怪兽作为对象
	local g=Duel.SelectTarget(tp,s.filter1,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e,tp)
	-- 设置从自己手卡·卡组·墓地特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK)
end
-- 定义①效果的处理函数：校验空位与对象表侧状态后特召同属性「灵使」/「凭依装着」，成功后再询问是否将对象怪兽变为里侧守备表示
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取①效果的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() or not tc:IsRelateToChain() then return end
	-- 向己方发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡·卡组·墓地选择1只满足 s.filter2 且不受王家长眠之谷影响的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter2),tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,1,nil,tc,e,tp)
	-- 【缺陷/YGO350】里侧特召缺少向对手公开确认：此处以 POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE 从包含手卡·卡组（非公开区域）特召有字段与属性限定的怪兽，但未在特召后检查是否里侧并调用 Duel.ConfirmCards(1-tp, g)。实际影响：对手无法通过系统确认玩家从手卡·卡组里侧守备特殊召唤的卡确实符合「灵使」/「凭依装着」及同属性条件。正确写法应在特召成功后补充：if g:GetFirst():IsFacedown() then Duel.ConfirmCards(1-tp,g) end
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)>0
		and tc:IsFaceup() and tc:IsCanTurnSet()
		-- 询问玩家是否将对象怪兽变成里侧守备表示
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否让对象怪兽变成里侧守备表示？"
		-- 插入效果中断，使后续改变表示形式与前面的特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 将作为对象的表侧表示怪兽变成里侧守备表示
		Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
	end
end
-- 定义②效果的对象过滤函数：可改变表示形式的怪兽
function s.posfilter(c)
	return c:IsCanChangePosition()
end
-- 定义②效果的发动检查与取对象函数：校验己方怪兽区存在可改变表示形式的怪兽并取其为对象（已限定己方LOCATION_MZONE）
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.posfilter(chkc) and chkc:IsControler(tp) end
	-- 检查发动合法性（chk==0）：确认自己怪兽区至少存在1只可改变表示形式且可成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.posfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向己方发送选择提示：请选择要改变表示形式的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 从自己怪兽区选择1只可改变表示形式的怪兽作为对象
	local g=Duel.SelectTarget(tp,s.posfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置改变对象怪兽表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
end
-- 定义②效果的处理函数：对象仍与连锁有联系时变更其表示形式（攻击↔守备，里侧守备变为表侧攻击）
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() then
		-- 将对象怪兽的表示形式变更：表侧/里侧攻击变为表侧守备，表侧/里侧守备变为表侧攻击
		Duel.ChangePosition(tc,POS_FACEUP_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)
	end
end
