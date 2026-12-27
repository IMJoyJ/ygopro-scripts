--コードブレイカー・ウイルスソードマン
-- 效果：
-- 效果怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤成功时，这张卡是互相连接状态的场合才能发动。从自己的手卡·卡组·墓地选1只「代码破坏者·零日」在作为连接怪兽所连接区的自己·对方场上特殊召唤。
-- ②：这张卡被对方破坏送去墓地的回合的结束阶段才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
function c84121193.initial_effect(c)
	-- 设置连接召唤手续：使用2只效果怪兽作为连接素材。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤成功时，这张卡是互相连接状态的场合才能发动。从自己的手卡·卡组·墓地选1只「代码破坏者·零日」在作为连接怪兽所连接区的自己·对方场上特殊召唤。（注意脚本缺陷：第 16 行误将 SetCondition 写成了 SetCost，详见第 16 行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(84121193,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,84121193)
	-- 将 c84121193.spcon1 注册为 e1 的代价回调。【脚本缺陷 YGO366】误将 e1:SetCondition(c84121193.spcon1) 写成了 e1:SetCost(c84121193.spcon1)。c84121193.spcon1 无 chk 形参且没有任何代价支付或写状态动作，只是纯发动条件检查（判断自身是否处于互相连接状态）。影响：e1 实际上缺少 Condition 回调，条件检查被错误放进 Cost 阶段并在 chk=0 与 chk=1 时重复调用；在涉及复制效果、无视代价或读取 Effect.GetCondition() 的引擎/脚本交互时会产生错误行为。正确写法：改为 e1:SetCondition(c84121193.spcon1)。
	e1:SetCost(c84121193.spcon1)
	e1:SetTarget(c84121193.sptg1)
	e1:SetOperation(c84121193.spop1)
	c:RegisterEffect(e1)
	-- ②的前置记录效果（不入连锁）：这张卡被对方破坏送去墓地时，给自己注册持续到本回合结束的标记，供②效果在结束阶段检测。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c84121193.regcon1)
	e2:SetOperation(c84121193.regop1)
	c:RegisterEffect(e2)
	-- ②：这张卡被对方破坏送去墓地的回合的结束阶段才能发动。这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(84121193,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,84121194)
	e3:SetCondition(c84121193.spcon2)
	e3:SetTarget(c84121193.sptg2)
	e3:SetOperation(c84121193.spop2)
	c:RegisterEffect(e3)
end
-- ①效果的实际发动条件函数（但被错误绑定到了 SetCost）：检查这张卡当前是否与至少1只其他连接怪兽处于互相连接状态。
function c84121193.spcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetMutualLinkedGroupCount()>0
end
-- ①效果的怪兽过滤：必须是「代码破坏者·零日」（8662794），且在自己或对方场上至少存在1个可用连接区域能以表侧表示特殊召唤该怪兽。
function c84121193.spfilter(c,e,tp)
	if not c:IsCode(8662794) then return false end
	local ok=false
	for p=0,1 do
		-- 获取玩家 p 场上所有被连接怪兽所指向的连接区域位掩码（并限定在主要怪兽区）。
		local zone=Duel.GetLinkedZone(p)&0xff
		-- 检查玩家 p 场上的可用连接区域是否有空位。
		ok=ok or (Duel.GetLocationCount(p,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,p,zone))
	end
	return ok
end
-- ①效果的目标检查：确认这张卡仍与本效果关联，且手卡·卡组·墓地中存在可特殊召唤到任意一方连接区的「代码破坏者·零日」。
function c84121193.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsRelateToEffect(e)
		-- 检查自己手卡、卡组、墓地是否存在至少1只符合 c84121193.spfilter 的「代码破坏者·零日」。
		and Duel.IsExistingMatchingCard(c84121193.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置本次连锁的操作信息：预计从自己手卡·卡组·墓地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
-- ①效果的处理：重新计算双方场上的可用连接区，从手卡·卡组·墓地选1只「代码破坏者·零日」（受王家长眠之谷影响过滤），再让玩家选择要特殊召唤到的具体格子并完成特殊召唤。
function c84121193.spop1(e,tp,eg,ep,ev,re,r,rp)
	local zone={}
	local flag={}
	for p=0,1 do
		-- 获取玩家 p 场上的连接区域位掩码（仅保留低8位主要怪兽区）。
		zone[p]=Duel.GetLinkedZone(p)&0xff
		-- 获取玩家 p 场上可用连接区域的空位信息 flag_tmp，并取反得到可用格子掩码。
		local _,flag_tmp=Duel.GetLocationCount(p,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone[p])
		flag[p]=(~flag_tmp)&0x7f
	end
	-- 计算玩家 0（先攻方）场上连接区域内的可用主要怪兽区空位数。
	local ft1=Duel.GetLocationCount(0,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone[0])
	-- 计算玩家 1（后攻方）场上连接区域内的可用主要怪兽区空位数。
	local ft2=Duel.GetLocationCount(1,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone[1])
	if ft1+ft2<=0 then return end
	-- 提示自己玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡·卡组·墓地选择1只「代码破坏者·零日」，同时通过 aux.NecroValleyFilter 排除受王家长眠之谷影响的墓地对象。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c84121193.spfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		if tc then
			local avail_zone=0
			for p=0,1 do
				if tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,p,zone[p]) then
					avail_zone=avail_zone|(flag[p]<<(p==tp and 0 or 16))
				end
			end
			-- 提示自己玩家选择要将怪兽特殊召唤到的格子位置。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)  --"请选择要移动到的位置"
			-- 让玩家从自己和对方场上的可用连接区域中选择1个空格（返回位置位掩码）。
			local sel_zone=Duel.SelectDisableField(tp,1,LOCATION_MZONE,LOCATION_MZONE,0x00ff00ff&(~avail_zone))
			local sump=0
			if sel_zone&0xff>0 then
				sump=tp
			else
				sump=1-tp
				sel_zone=sel_zone>>16
			end
			-- 将选中的「代码破坏者·零日」以表侧表示特殊召唤到所选玩家场上的对应连接区格子。
			Duel.SpecialSummon(tc,0,tp,sump,false,false,POS_FACEUP,sel_zone)
		end
	end
end
-- ②的前置记录条件：这张卡因破坏送去墓地、操作者为对方（rp==1-tp）且送墓前的控制者为自己。
function c84121193.regcon1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY) and rp==1-tp and c:IsPreviousControler(tp)
end
-- 给这张卡注册临时标记（flag 84121193），持续到离场、状态重置或本回合结束。
function c84121193.regop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c:RegisterFlagEffect(84121193,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- ②效果的发动条件：检查这张卡在本回合是否已注册过“被对方破坏送去墓地”的标记。
function c84121193.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(84121193)>0
end
-- ②效果的目标检查：确认自己怪兽区有空位且这张卡能从墓地特殊召唤。
function c84121193.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置本次连锁的操作信息：预计将墓地的这张卡特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
-- ②效果的处理：若这张卡仍与本效果关联则从墓地特殊召唤，并赋予离场时除外的重定向效果。
function c84121193.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡从墓地以表侧表示特殊召唤到自己场上，并确认成功。
		if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
			-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			e1:SetValue(LOCATION_REMOVED)
			c:RegisterEffect(e1)
		end
	end
end
