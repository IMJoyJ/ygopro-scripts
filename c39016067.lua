--竜剣士ウィンドユニコーンP
-- 效果：
-- ←2 【灵摆】 2→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：另一边的自己的灵摆区域有卡存在的场合，可以从以下效果选择1个发动。
-- ●这张卡特殊召唤。
-- ●这张卡破坏，自己的灵摆区域1张5星以下的灵摆怪兽卡特殊召唤。
-- 【怪兽效果】
-- 这个卡名的②的怪兽效果1回合只能使用1次。
-- ①：只要灵摆召唤的这张卡在怪兽区域存在，这张卡不会被对方的效果破坏，对方不能把这张卡作为效果的对象。
-- ②：自己·对方回合，以自己场上1张灵摆怪兽卡和对方场上1张卡为对象才能发动。那些卡回到手卡。
local s,id,o=GetID()
-- 卡片初始化函数，注册灵摆属性、灵摆起动效果e1、怪兽抗性永续效果e2/e3以及怪兽诱发即时效果e4
function s.initial_effect(c)
	-- 为这张卡启用灵摆属性（添加灵摆召唤和作为灵摆卡发动的相关处理）
	aux.EnablePendulumAttribute(c)
	-- 灵摆效果①：这个卡名的灵摆效果1回合只能使用1次。另一边的自己的灵摆区域有卡存在的场合，可以从以下效果选择1个发动（●这张卡特殊召唤。●这张卡破坏，自己的灵摆区域1张5星以下的灵摆怪兽卡特殊召唤。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"灵摆效果发动"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.pencon)
	e1:SetTarget(s.pentg)
	e1:SetOperation(s.penop)
	c:RegisterEffect(e1)
	-- 怪兽效果①：只要灵摆召唤的这张卡在怪兽区域存在，对方不能把这张卡作为效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.protcon)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 使用 aux.tgoval 限定仅不会成为对方的卡的效果的对象
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	-- 使用 aux.indoval 限定仅不会被对方的卡的效果破坏（与e2共同构成怪兽效果①：只要灵摆召唤的这张卡在怪兽区域存在，这张卡不会被对方的效果破坏，对方不能把这张卡作为效果的对象。）
	e3:SetValue(aux.indoval)
	c:RegisterEffect(e3)
	-- 怪兽效果②：这个卡名的②的怪兽效果1回合只能使用1次。自己·对方回合，以自己场上1张灵摆怪兽卡和对方场上1张卡为对象才能发动。那些卡回到手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"回到手卡"
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetHintTiming(TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e4:SetCountLimit(1,id+o)
	e4:SetTarget(s.thtg)
	e4:SetOperation(s.thop)
	c:RegisterEffect(e4)
end
-- 灵摆效果①的发动条件函数，检查左右两个灵摆区域是否同时存在卡
function s.pencon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己左右两个灵摆区域（序号0和1）是否都有卡存在，以此判定另一边灵摆区域有卡
	return Duel.GetFieldCard(tp,LOCATION_PZONE,0) and Duel.GetFieldCard(tp,LOCATION_PZONE,1)
end
-- 过滤函数，检查卡片是否是5星以下、灵摆类型且能被效果e以常规方式特殊召唤
function s.penspfilter(c,e,tp)
	return c:IsLevelBelow(5) and c:IsType(TYPE_PENDULUM) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 灵摆效果①的发动检查与效果选项选择函数，判断能否执行选项1（自身特召）或选项2（自破并特召灵摆区怪兽），并设置对应的操作信息
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查选项1是否可执行：这张卡自身能否被特殊召唤且自己怪兽区有空位
	local b1=c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	-- 检查选项2是否可执行：除自身外自己灵摆区域是否存在满足 s.penspfilter 条件的灵摆怪兽卡
	local b2=Duel.IsExistingMatchingCard(s.penspfilter,tp,LOCATION_PZONE,0,1,c,e,tp)
		-- 同时要求自己怪兽区域有可用空位以进行特殊召唤
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	if chk==0 then return b1 or b2 end
	-- 让玩家tp在满足条件的选项中选择要发动的效果（1为自身特召，2为自身破坏并特召另一张灵摆怪兽）
	local op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,2),1},  --"这张卡特殊召唤"
			{b2,aux.Stringid(id,3),2})  --"这张卡破坏"
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		-- 选择选项1时设置操作信息：预计将这张卡特殊召唤
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	elseif op==2 then
		e:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
		-- 选择选项2时设置操作信息：预计将这张卡破坏
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,c,1,0,0)
		-- 选择选项2时设置操作信息：预计从自己灵摆区域特殊召唤1张卡
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_PZONE)
	end
end
-- 灵摆效果①的效果处理函数，根据发动时选择的选项执行自身特召或破坏自身后特召灵摆区的5星以下灵摆怪兽
function s.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op=e:GetLabel()
	if op==1 then
		-- 选项1处理：将这张卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	elseif op==2 then
		-- 选项2处理：将这张卡作为效果破坏，若成功破坏且自己怪兽区有空位则继续处理
		if Duel.Destroy(c,REASON_EFFECT)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			-- 从自己灵摆区域获取满足 s.penspfilter 条件的所有可特殊召唤的灵摆怪兽卡
			local sg=Duel.GetMatchingGroup(s.penspfilter,tp,LOCATION_PZONE,0,nil,e,tp)
			if #sg==0 then return end
			if #sg==1 then
				-- 若满足条件的卡只有1张，直接将其表侧表示特殊召唤
				Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
				return
			end
			if #sg>1 then
				-- 若满足条件的卡超过1张，提示玩家tp选择要特殊召唤的卡
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				local g=sg:Select(tp,1,1,nil)
				-- 将玩家选择的1张灵摆怪兽卡表侧表示特殊召唤到自己场上
				Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
-- 怪兽效果①的适用条件函数，检查这张卡是否通过灵摆召唤方式出场
function s.protcon(e)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_PENDULUM)
end
-- 过滤函数，检查卡片是否是自己控制、表侧表示且原本卡片类型为灵摆怪兽的卡（可同时匹配怪兽区和灵摆区的灵摆怪兽卡）
function s.thfilter(c,tp)
	return (c:GetOriginalType()&(TYPE_PENDULUM|TYPE_MONSTER)==TYPE_PENDULUM|TYPE_MONSTER) and c:IsFaceup() and c:IsControler(tp)
end
-- 怪兽效果②的取对象函数，从双方场上筛选可作为对象且能回到手卡的卡并选择2张作为对象（【真缺陷】第103行与第112行误用 aux.AND 透传参数给 Card.IsAbleToHand，详见对应行注释）
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 【真实缺陷/YGO118】aux.AND 会将额外实参 e 同时透传给 Card.IsCanBeEffectTarget(c,e) 和 Card.IsAbleToHand(c,e)；据 ocgcore libcard.cpp:2430-2442，Card.IsAbleToHand 若收到第2参数会将其 lua_tointeger 后覆盖 core.reason_player，传入 Effect userdata e 会被转为 0，导致 tp==1 发动时错误地按玩家 0 的“不能回手”限制（is_capable_send_to_hand(0)）进行判定；应改为独立过滤函数 function(c) return c:IsCanBeEffectTarget(e) and c:IsAbleToHand() end
	local g=Duel.GetMatchingGroup(aux.AND(Card.IsCanBeEffectTarget,Card.IsAbleToHand),tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,e)
	if chk==0 then return g:CheckSubGroup(s.thcheck,2,2,tp) end
	-- 提示玩家tp选择要返回手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	local sg=g:SelectSubGroup(tp,s.thcheck,false,2,2,tp)
	-- 将选出的2张卡设置为当前连锁的效果对象
	Duel.SetTargetCard(sg)
	-- 设置操作信息：预计将选中的2张对象卡返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,sg,2,0,0)
end
-- 组合检查函数，确保选出的2张卡包含1张自己场上的灵摆怪兽卡和1张对方场上能回手的卡（【真缺陷】第112行误用 aux.AND 透传 1-tp 给 Card.IsAbleToHand，详见第112行注释）
function s.thcheck(g,tp)
	return g:IsExists(s.thfilter,1,nil,tp)
		-- 【真实缺陷/YGO118】aux.AND 会将 1-tp 同时透传给 Card.IsControler(c,1-tp) 和 Card.IsAbleToHand(c,1-tp)；据 ocgcore libcard.cpp:2435-2436，这会错误地检查对方玩家(1-tp)而非发动者(tp/core.reason_player)是否受“不能回手”限制影响（且上层 g 已做过 IsAbleToHand 判定）；修复第103行后此处应仅保留 Card.IsControler(c,1-tp) 或改为独立函数 function(c) return c:IsControler(1-tp) and c:IsAbleToHand() end
		and g:IsExists(aux.AND(Card.IsControler,Card.IsAbleToHand),1,nil,1-tp)
end
-- 怪兽效果②的效果处理函数，将仍与本次连锁保持联系的对象卡返回手卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍保持联系的所有对象卡
	local g=Duel.GetTargetsRelateToChain()
	if #g>0 then
		-- 将这些对象卡以效果为原因返回各自持有者的手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
