--幻想の邪眼－サクリファイス
local s,id,o=GetID()
-- 初始化卡片效果：设置苏生限制，注册①的解放场上怪兽进行仪式召唤的起动效果、②的战斗伤害反射效果及③的无效对方怪兽并吸收装备的诱发即时效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- ①：把自己场上2只怪兽解放才能发动。手卡的这张卡当作仪式召唤从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的战斗发生的对自己的战斗伤害由对方代为承受。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_REFLECT_BATTLE_DAMAGE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ③：自己·对方的主要阶段，以对方场上1只表侧表示的效果怪兽为对象才能发动。那只怪兽的效果无效，当作装备魔法卡使用给这张卡装备，装备期间这张卡攻击力上升2000。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetHintTiming(0,TIMING_MAIN_END)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.discon)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
-- 解放素材组检查函数：校验必须优先使用的代替解放卡（如「灵魂交错」），并确保解放后怪兽区有空位可供特招。
function s.relcheck(g,tp,mustg)
	local mc=mustg:GetCount()
	if mc>=2 then
		local tc=g:GetFirst()
		while tc do
			if not mustg:IsContains(tc) then return false end
			tc=g:GetNext()
		end
	elseif mc==1 and not g:IsContains(mustg:GetFirst()) then
		return false
	end
	-- 检查释放所选怪兽后己方主怪兽区是否有空位且这些怪兽确实可被解放。
	return aux.mzctcheckrel(g,tp)
end
-- ①效果代价函数：从己方场上选择2只可解放的怪兽作为代价解放（处理代替解放次数）。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取己方场上可解放的怪兽卡片组。
	local rg=Duel.GetReleaseGroup(tp)
	local mustg=rg:Filter(Card.IsHasEffect,nil,EFFECT_EXTRA_RELEASE)
	if chk==0 then return rg:CheckSubGroup(s.relcheck,2,2,tp,mustg) end
	-- 提示玩家选择要解放的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local g=rg:SelectSubGroup(tp,s.relcheck,false,2,2,tp,mustg)
	-- 消耗被选中卡上附带的额外代替解放次数限制。
	aux.UseExtraReleaseCount(g,tp)
	-- 将选中的2只怪兽作为发动代价解放。
	Duel.Release(g,REASON_COST)
end
-- ①效果目标检查：确认自身能以仪式召唤方式特殊召唤并设置操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) end
	-- 声明本次操作包含将自身特殊召唤的信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：若自身仍与连锁相关，则当作仪式召唤特殊召唤到场上并完成正规召唤手续。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍在手卡且与连锁关联，并执行仪式召唤。
	if c:IsRelateToChain() and Duel.SpecialSummon(c,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)~=0 then
		c:CompleteProcedure()
	end
end
-- ③效果发动条件：确认当前处于自己或对方的主要阶段。
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否为主要阶段。
	return Duel.IsMainPhase()
end
-- ③效果目标过滤函数：筛选表侧表示、未被无效且控制权可转移的效果怪兽。
function s.disfilter(c)
	-- 检查怪兽是否为可被无效的表侧效果怪兽且能转移控制权。
	return aux.NegateEffectMonsterFilter(c) and c:IsAbleToChangeControler()
end
-- ③效果对象选择与检查：在主要阶段检查对方怪兽区存在可无效装备的怪兽且己方魔陷区有空位，选取1只为对象。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and s.disfilter(chkc) end
	-- 检查对方怪兽区是否有符合条件的目标且己方魔陷区至少有1个空位。
	if chk==0 then return Duel.IsExistingTarget(s.disfilter,tp,0,LOCATION_MZONE,1,nil) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
	-- 提示玩家选择要无效效果的对方怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 指定对方场上1只符合条件的效果怪兽作为对象。
	local g=Duel.SelectTarget(tp,s.disfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 声明本次操作包含使对象怪兽效果无效的信息。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ③效果处理：先无效对象怪兽的效果，随后若自身仍在场上表侧存在则将其装备给自身并赋予加攻2000效果，否则送墓。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取③效果指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToChain() and tc:IsCanBeDisabledByEffect(e,true) then
		-- 使与该对象怪兽相关的当前连锁效果无效化。
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 使对象怪兽场上效果无效（赋予EFFECT_DISABLE）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 使对象怪兽已发动的效果无效（赋予EFFECT_DISABLE_EFFECT）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		if c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsRelateToChain() then
			-- 将对象怪兽当作装备卡装备给自身，若装备失败则中止处理。
			if not Duel.Equip(tp,tc,c,false) then return end
			-- 限制该卡只能作为装备卡装备给效果发动者自身。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e3:SetCode(EFFECT_EQUIP_LIMIT)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			e3:SetValue(s.eqlimit)
			tc:RegisterEffect(e3)
			-- 只要这张卡以这个效果把怪兽装备，这张卡的攻击力上升2000。
			local e4=Effect.CreateEffect(c)
			e4:SetType(EFFECT_TYPE_EQUIP)
			e4:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_OWNER_RELATE)
			e4:SetCode(EFFECT_UPDATE_ATTACK)
			e4:SetReset(RESET_EVENT+RESETS_STANDARD)
			e4:SetValue(2000)
			tc:RegisterEffect(e4)
		else
			-- 若自身已不在场上表侧表示存在，按规则将对象怪兽送去墓地。
			Duel.SendtoGrave(tc,REASON_RULE)
		end
	end
end
-- 装备限制校验函数：仅允许装备给最初创建该效果的怪兽自身。
function s.eqlimit(e,c)
	return e:GetOwner()==c
end
