--最果てのゴーティス
-- 效果：
-- 鱼族调整1只以上＋调整以外的怪兽1只以上
-- ①：这张卡的原本攻击力变成除外状态的怪兽数量×500。
-- ②：对方回合，这张卡同调召唤的场合才能发动。场上的卡全部除外。
-- ③：这张卡从怪兽区域除外的下个回合的准备阶段才能发动。除外状态的这张卡特殊召唤。
local s,id,o=GetID()
-- 初始化最远方的魊影的效果：设置苏生限制与同调召唤手续，注册①原本攻击力变动永续效果、②对方回合S召唤全场除外诱发效果、③除外登记与下回合准备阶段自苏生效果，以及④素材检查效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置同调召唤手续：鱼族调整1只以上＋调整以外的怪兽1只以上（借助aux.AddSynchroMixProcedure与s.mfilter允许多名鱼族调整与非调整）。
	aux.AddSynchroMixProcedure(c,aux.Tuner(Card.IsRace,RACE_FISH),aux.NonTuner(nil),nil,s.mfilter,0,99)
	-- 「①：这张卡的原本攻击力变成除外状态的怪兽数量×500。」
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SET_BASE_ATTACK)
	e0:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e0:SetRange(LOCATION_MZONE)
	e0:SetValue(s.atkval)
	c:RegisterEffect(e0)
	-- 「②：对方回合，这张卡同调召唤的场合才能发动。场上的卡全部除外。」
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(s.rmcon)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	-- 注册自身被除外时的不入连锁永续触发效果，用于记录除外发生的回合数及持续至下回合结束的FlagEffect。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_REMOVE)
	e2:SetOperation(s.spreg)
	c:RegisterEffect(e2)
	-- 「③：这张卡从怪兽区域除外的下个回合的准备阶段才能发动。除外状态的这张卡特殊召唤。」
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetRange(LOCATION_REMOVED)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- 注册素材检查效果，用于在同调召唤素材确认时检查是否使用了2只以上的调整。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_MATERIAL_CHECK)
	e4:SetValue(s.valcheck)
	c:RegisterEffect(e4)
end
-- 额外同调素材过滤函数：允许追加任意数量的鱼族调整或非调整怪兽。
function s.mfilter(c,syncard)
	return (c:IsRace(RACE_FISH) and c:IsTuner(syncard)) or c:IsNotTuner(syncard)
end
-- ①效果的除外怪兽过滤函数：判定是否为表侧表示的怪兽卡。
function s.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end
-- ①效果的攻击力数值计算函数：统计双方除外区表侧表示怪兽总数并乘以500。
function s.atkval(e,c)
	-- 返回双方除外区表侧表示怪兽数量乘以500作为原本攻击力数值。
	return Duel.GetMatchingGroupCount(s.filter,0,LOCATION_REMOVED,LOCATION_REMOVED,nil)*500
end
-- ②效果的发动条件：判定是否为同调召唤成功且在对方回合（详见id 13关于YGO104的说明）。
function s.rmcon(e)
	local c=e:GetHandler()
	-- 【YGO104提示/规范性警告】检查这张卡是否为同调召唤且当前回合玩家不等于召唤玩家。经查ocgcore/operations.cpp与libcard.cpp，正常同调召唤流程中GetSummonPlayer()必设为实际召唤玩家0或1，不会保持PLAYER_NONE，因此在当前条件下无实际运行时错误；但按YGO104防御性规范，显式写成c:GetSummonPlayer()==1-Duel.GetTurnPlayer()更严谨（可防异常PLAYER_NONE导致~=误判）。
	return c:IsSummonType(SUMMON_TYPE_SYNCHRO) and Duel.GetTurnPlayer()~=c:GetSummonPlayer()
end
-- ②效果的目标处理：获取双方场上可被除外的全部卡，确认至少1张并登记全场除外操作信息。
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取双方场上所有可被除外的卡片组。
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if chk==0 then return #g>0 end
	-- 向引擎登记除外操作信息（CATEGORY_REMOVE），预计除外对象为场上全部可除外卡。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,0,0)
end
-- ②效果的处理函数：再次获取场上可被除外的全部卡并表侧表示除外。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取效果处理时双方场上可被除外的全部卡片组。
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 将场上全部可被除外的卡以表侧表示（POS_FACEUP）和效果原因（REASON_EFFECT）除外。
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
-- 除外登记效果的处理函数：记录被除外的当前回合数，并给这张卡添加持续2个回合结束的标识效果。
function s.spreg(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前决斗的总回合数。
	local ct=Duel.GetTurnCount()
	e:SetLabel(ct)
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,2)
end
-- ③效果的发动条件：判定当前回合数不等于被除外的回合数、仍持有标识效果且之前位置在怪兽区域。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查当前回合数与记录的除外回合数不同（即下个回合起）且自身仍带有id对应的FlagEffect。
	return e:GetLabelObject():GetLabel()~=Duel.GetTurnCount() and c:GetFlagEffect(id)>0
		and c:IsPreviousLocation(LOCATION_MZONE)
end
-- ③效果的目标处理：检查自己主要怪兽区有空位且除外状态的这张卡可被正常特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向引擎登记特殊召唤操作信息，对象为除外状态的这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ③效果的处理函数：若这张卡仍与当前效果保持联系，则从除外区表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将自身以表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- ④素材检查函数：检测同调素材中是否包含至少2只调整怪兽，若是则附加不可无效、不可复制的内部标识效果（卡号21142671）。
function s.valcheck(e,c)
	local g=c:GetMaterial()
	if g:IsExists(Card.IsType,2,nil,TYPE_TUNER) then
		-- 为自身注册以卡号21142671为code的不可无效/不可复制单卡标记效果（持续至该回合结束且不因上场重置），供相关联卡片检测多调整同调召唤状态。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
		e1:SetCode(21142671)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
