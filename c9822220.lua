--天獄の王
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：自己主要阶段才能发动。手卡的这张卡直到对方回合结束时公开。这个效果公开期间，场上的里侧表示卡不会被效果破坏。
-- ②：盖放的魔法·陷阱卡发动的场合才能发动。这张卡从手卡特殊召唤。以在手卡被公开中的状态把这个效果发动的场合，可以再从卡组把1张魔法·陷阱卡在自己场上盖放。那张卡在下个回合的结束阶段除外。
local s,id,o=GetID()
-- 注册天狱之王的初始效果：①手卡起动公开自身并提供里侧破坏抗性；②盖放的魔陷发动时从手卡特殊召唤并在公开中时可追加盖放魔陷。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：自己主要阶段才能发动。手卡的这张卡直到对方回合结束时公开。这个效果公开期间，场上的里侧表示卡不会被效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：盖放的魔法·陷阱卡发动的场合才能发动。这张卡从手卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"这张卡从手卡特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_HAND)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 定义①效果的处理函数：为自身注册持续到对方回合结束的标识与公开效果，并注册受该标识约束的全局里侧卡效果破坏抗性。
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local fid=c:GetFieldID()
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN,EFFECT_FLAG_CLIENT_HINT,1,fid,66)
	-- 手卡的这张卡直到对方回合结束时公开。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_PUBLIC)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
	c:RegisterEffect(e1)
	-- 这个效果公开期间，场上的里侧表示卡不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e2:SetTargetRange(LOCATION_ONFIELD,LOCATION_ONFIELD)
	e2:SetLabel(fid)
	e2:SetLabelObject(c)
	e2:SetCondition(s.indcon)
	e2:SetTarget(s.indtg)
	e2:SetValue(1)
	-- 【真实脚本缺陷 / YGO334】e2 是通过 Duel.RegisterEffect 注册的全局效果，ocgcore 对全局效果不处理 RESET_EVENT，此处 RESET_EVENT+RESETS_STANDARD 属于冗余无效标志（引擎仅响应 RESET_PHASE+PHASE_END+RESET_OPPO_TURN）。不过因 s.indcon 会校验卡片 c 上带 RESET_EVENT+RESETS_STANDARD 的标识效果，实际对局中不会在 c 离场后错误残留破坏抗性。应简写为 e2:SetReset(RESET_PHASE+PHASE_END+RESET_OPPO_TURN)。
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
	-- 为自己玩家注册全局永续效果 e2，使场上里侧表示卡在条件满足时不会被效果破坏。
	Duel.RegisterEffect(e2,tp)
end
-- 定义 e2 的适用条件：检查公开中的天狱之王本体是否仍带有匹配的标识效果标签。
function s.indcon(e)
	local c=e:GetLabelObject()
	return c:GetFlagEffectLabel(id)==e:GetLabel()
end
-- 定义 e2 的作用对象过滤：仅影响里侧表示的卡。
function s.indtg(e,c)
	return c:IsFacedown()
end
-- 定义②效果的发动条件：发动的是魔法·陷阱卡的卡的发动，且不是从手卡发动（即盖放后发动的魔法·陷阱卡）。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
		and not re:GetHandler():IsStatus(STATUS_ACT_FROM_HAND)
end
-- 定义②效果的发动检查与目标函数：检查自己怪兽区有空位且自身能被特殊召唤，并根据当前是否处于公开状态记录标签与设置效果分类。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区域是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向引擎登记本效果将特殊召唤自身（1张卡）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	if c:IsPublic() then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET)
		e:SetLabel(1)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e:SetLabel(0)
	end
end
-- 定义可盖放卡的过滤函数：属于魔法·陷阱卡且可以盖放。
function s.setfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
-- 定义②效果的处理函数：将自身从手卡特殊召唤；若发动时处于公开状态且卡组有可盖放的魔陷，可选择1张盖放并注册下个回合结束阶段除外的延迟效果。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍与效果保持联系，并以表侧表示从手卡特殊召唤到自己场上，判断是否成功。
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 获取自己卡组中所有可盖放的魔法·陷阱卡。
		local g=Duel.GetMatchingGroup(s.setfilter,tp,LOCATION_DECK,0,nil)
		-- 检查发动时记录的公开状态标签为1、卡组有可选魔陷，并询问玩家是否盖放1张魔法·陷阱卡。
		if e:GetLabel()==1 and g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否从卡组把1张魔法·陷阱卡盖放？"
			-- 中断当前效果处理，使后续盖放与特殊召唤视为不同时处理。
			Duel.BreakEffect()
			-- 向玩家发出选择要盖放的卡的界面提示。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将选中的魔法·陷阱卡盖放到自己场上。
			Duel.SSet(tp,sg)
			local tc=sg:GetFirst()
			tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_REDIRECT,0,1)
			-- 那张卡在下个回合的结束阶段除外。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetCode(EVENT_PHASE+PHASE_END)
			e1:SetCountLimit(1)
			e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
			-- 记录目标回合数（当前回合数+1，即下个回合）用于结束阶段判定。
			e1:SetLabel(Duel.GetTurnCount()+1)
			e1:SetLabelObject(tc)
			e1:SetReset(RESET_PHASE+PHASE_END,2)
			e1:SetCondition(s.rmcon)
			e1:SetOperation(s.rmop)
			-- 为自己注册下个回合结束阶段将盖放卡除外的延迟诱发永续效果。
			Duel.RegisterEffect(e1,tp)
		end
	end
end
-- 定义延迟除外效果的发动条件：若盖放卡上的标识仍在且当前为目标回合则触发，若标识已失效则主动重置该效果。
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffect(id)~=0 then
		-- 判断当前回合数是否等于发动时记录的下一回合数。
		return Duel.GetTurnCount()==e:GetLabel()
	else
		e:Reset()
		return false
	end
end
-- 定义延迟除外效果的处理函数：提示发动卡片动画并将盖放的卡表侧除外。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 显示天狱之王的卡片提示动画（不入连锁处理）。
	Duel.Hint(HINT_CARD,0,id)
	local tc=e:GetLabelObject()
	-- 将目标魔法·陷阱卡以表侧表示按效果原因除外。
	Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
end
