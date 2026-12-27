--パペット・キング
-- 效果：
-- ①：对方用抽卡以外的方法从卡组把怪兽加入手卡时才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡的①的效果特殊召唤成功的场合，下次的自己回合的结束阶段发动。这张卡破坏。
function c3167573.initial_effect(c)
	-- ①：对方用抽卡以外的方法从卡组把怪兽加入手卡时才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(3167573,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_TO_HAND)
	e1:SetCondition(c3167573.spcon)
	e1:SetTarget(c3167573.sptg)
	e1:SetOperation(c3167573.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的①的效果特殊召唤成功的场合，下次的自己回合的结束阶段发动。这张卡破坏。（脚本问题：该效果未设置CATEGORY_DESTROY分类及SetOperationInfo，详见第57行说明）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c3167573.descon)
	e2:SetOperation(c3167573.desop)
	c:RegisterEffect(e2)
	e1:SetLabelObject(e2)
end
-- 过滤条件：筛选对方（1-tp）控制、此前位置为卡组（LOCATION_DECK）、非抽卡原因（not REASON_DRAW）的怪兽卡（TYPE_MONSTER），且已公开确认（非STATUS_TO_HAND_WITHOUT_CONFIRM）
function c3167573.cfilter(c,tp)
	return c:IsControler(1-tp) and c:IsPreviousLocation(LOCATION_DECK) and not c:IsReason(REASON_DRAW)
		and c:IsType(TYPE_MONSTER) and not c:IsStatus(STATUS_TO_HAND_WITHOUT_CONFIRM)
end
-- ①效果发动条件：事件卡组eg中存在至少1张满足cfilter条件的对方怪兽
function c3167573.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c3167573.cfilter,1,nil,tp)
end
-- ①效果发动检查与对象信息设置：确认自己怪兽区有空位且这张卡可以从手卡特殊召唤
function c3167573.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在至少1个空位，确保有位置特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置连锁操作信息：声明将发动效果的这张卡（e:GetHandler()）特殊召唤，数量为1
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：若这张卡仍在手卡且与效果有联系，则以表侧表示特殊召唤到自己场上，并注册下次自己回合结束阶段自毁的标记和回合数
function c3167573.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示（POS_FACEUP）特殊召唤到自己场上，并判断返回值是否不为0（即是否特殊召唤成功）
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		local e2=e:GetLabelObject()
		-- 判断当前是否为自己的回合（回合玩家是否等于tp）
		if Duel.GetTurnPlayer()==tp then
			c:RegisterFlagEffect(3167573,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_SELF_TURN,0,2)
			-- 若是在自己回合特殊召唤成功，则将e2的Label设为当前回合数+2（即跳过本回合结束阶段，在下一次自己回合的结束阶段触发自毁）
			e2:SetLabel(Duel.GetTurnCount()+2)
		else
			c:RegisterFlagEffect(3167573,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_SELF_TURN,0,1)
			-- 若是在对方回合特殊召唤成功，则将e2的Label设为当前回合数+1（即紧接着的自己回合结束阶段触发自毁）
			e2:SetLabel(Duel.GetTurnCount()+1)
		end
	end
end
-- ②效果发动条件：这张卡带有3167573标记效果且当前回合数等于e2记录的Label回合数
function c3167573.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 同时校验这张卡是否存在3167573的FlagEffect（确认是由①效果特召并在场）以及当前总回合数是否到达预定的下次自己回合
	return e:GetHandler():GetFlagEffect(3167573)>0 and Duel.GetTurnCount()==e:GetLabel()
end
-- ②效果处理：清零Label并破坏这张卡
function c3167573.desop(e,tp,eg,ep,ev,re,r,rp)
	e:SetLabel(0)
	-- 以效果原因（REASON_EFFECT）破坏这张卡自身。【脚本缺陷/YGO402】e2是入连锁的诱发必发效果，Operation调用了Duel.Destroy但注册e2时缺少e2:SetCategory(CATEGORY_DESTROY)（亦未设置SetTarget调用SetOperationInfo），可能导致星尘龙等依赖Category/OperationInfo检测破坏效果的卡片无法正确判定或连锁；应在e2注册时补齐SetCategory(CATEGORY_DESTROY)及对应OperationInfo。
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
