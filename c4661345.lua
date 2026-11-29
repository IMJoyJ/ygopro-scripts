--方界防陣
local s,id,o=GetID()
-- 初始化卡片效果，注册①无效攻击并特召「方界」怪兽、②墓地除外保护「方界」卡的效果
function s.initial_effect(c)
	-- ①：对方怪兽的攻击宣言时才能发动。那次攻击无效。那之后，可以从手卡·卡组把最多2只「方界」怪兽无视召唤条件特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(s.condition)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己场上1张表侧表示的「方界」卡为对象才能发动。这个回合，只要那张卡在场上表侧表示存在，以那张卡为对象的对方的效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 设置②效果的发动代价为将墓地的这张卡表侧表示除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.detg)
	e2:SetOperation(s.deop)
	c:RegisterEffect(e2)
end
-- ①效果发动条件：判断宣布攻击的怪兽是否由对方控制
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查攻击怪兽的控制者是否为对方玩家(1-tp)
	return Duel.GetAttacker():IsControler(1-tp)
end
-- 过滤函数：筛选可以无视召唤条件特殊召唤的「方界」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xe3) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ①效果处理：使对方攻击无效，之后可选从手卡·卡组无视召唤条件特召最多2只「方界」怪兽
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 无效本次攻击，若无效失败则直接结束效果处理
	if not Duel.NegateAttack() then return end
	-- 获取自己主要怪兽区的可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	if ft>2 then ft=2 end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 检查手卡·卡组中是否存在符合s.spfilter条件的可特召怪兽
	if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp)
		-- 检查可用空位大于0并询问玩家是否继续特殊召唤「方界」怪兽
		and ft>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 中断效果连贯处理，使攻击无效与后续特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 发送提示信息，让玩家选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己手卡·卡组选择1至ft只符合条件的「方界」怪兽
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,ft,nil,e,tp)
		if g:GetCount()>0 then
			-- 无视召唤条件将所选怪兽在自己场上表侧表示特殊召唤
			Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
		end
	end
end
-- 过滤函数：筛选表侧表示的「方界」卡
function s.defilter(c)
	return c:IsFaceup() and c:IsSetCard(0xe3)
end
-- ②效果目标检查与取对象：选择自己场上1张表侧表示的「方界」卡作为效果对象
function s.detg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsOnField() and s.defilter(chkc) end
	-- 检查自己场上是否存在可作为对象的表侧表示「方界」卡
	if chk==0 then return Duel.IsExistingTarget(s.defilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 发送提示信息，让玩家选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 取自己场上1张表侧表示的「方界」卡为对象
	Duel.SelectTarget(tp,s.defilter,tp,LOCATION_ONFIELD,0,1,1,nil)
end
-- ②效果处理：为对象卡添加标识，并在本回合注册无效以该卡为对象的对方连锁效果的持续效果
function s.deop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取取对象的第一张卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsFaceup() and tc:IsOnField() then
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))
		-- 这个回合，只要对象卡在场上表侧表示存在，以该卡为对象的对方效果在效果处理时无效化。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAIN_SOLVING)
		e1:SetOperation(s.disop)
		e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetLabelObject(tc)
		-- 为玩家tp注册本回合生效的场地持续效果e1
		Duel.RegisterEffect(e1,tp)
	end
end
-- 过滤函数：判断卡片是否为目标卡tc且仍持有本效果付与的标识
function s.disfilter(c,e,tp)
	return c==e:GetLabelObject() and c:GetFlagEffect(id)>0
end
-- 连锁处理时的无效化处理：若为对方发动且以对象卡为目标的可无效连锁，则无效该效果
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 若当前处理连锁的玩家是自己，或该连锁不可被无效，则直接返回
	if ep==tp or not Duel.IsChainDisablable(ev) then return end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return end
	-- 获取当前处理连锁(ev)所指定的对象卡片组
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	if g and g:IsExists(s.disfilter,1,nil,e,tp) then
		-- 提示发动卡片效果动画，标明本卡的持续效果生效
		Duel.Hint(HINT_CARD,0,id)
		-- 无效当前正在处理的连锁ev的效果
		Duel.NegateEffect(ev)
	end
end
