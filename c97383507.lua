--ダークナイト＠イグニスター
-- 效果：
-- 卡名不同的怪兽3只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡所连接区有怪兽特殊召唤的场合才能发动（伤害步骤也能发动）。从自己墓地把4星以下的「@火灵天星」怪兽尽可能在作为这张卡所连接区的自己场上效果无效特殊召唤。
-- ②：这张卡战斗破坏对方怪兽时才能发动。从自己墓地选1只电子界族怪兽特殊召唤。
function c97383507.initial_effect(c)
	-- 添加连接召唤手续：使用3只满足 lcheck（卡名各不相同）的怪兽作为连接素材
	aux.AddLinkProcedure(c,nil,3,3,c97383507.lcheck)
	c:EnableReviveLimit()
	-- ①：这张卡所连接区有怪兽特殊召唤的场合才能发动（伤害步骤也能发动）。从自己墓地把4星以下的「@火灵天星」怪兽尽可能在作为这张卡所连接区的自己场上效果无效特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(97383507,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,97383507)
	e1:SetCondition(c97383507.spcon1)
	e1:SetTarget(c97383507.sptg1)
	e1:SetOperation(c97383507.spop1)
	c:RegisterEffect(e1)
	-- ②：这张卡战斗破坏对方怪兽时才能发动。从自己墓地选1只电子界族怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(97383507,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetCountLimit(1,97383508)
	-- 限定发动条件：此卡因战斗破坏对方怪兽且该怪兽为对方怪兽（使用 aux.bdocon 判定）
	e2:SetCondition(aux.bdocon)
	e2:SetTarget(c97383507.sptg2)
	e2:SetOperation(c97383507.spop2)
	c:RegisterEffect(e2)
end
-- 定义连接素材校验函数 lcheck：检查选中的素材组中所有怪兽的连接卡名种类数等于素材数量，即卡名互不相同
function c97383507.lcheck(g,lc)
	return g:GetClassCount(Card.GetLinkCode)==g:GetCount()
end
-- 定义辅助过滤函数 cfilter：检查怪兽 c 是否包含在指定的连接区卡片组 lg 中
function c97383507.cfilter(c,lg)
	return lg:IsContains(c)
end
-- 定义①效果的发动条件 spcon1：获取这张卡当前所连接区的卡片组 lg，判断本次特殊召唤事件组 eg 中是否存在位于 lg 内的怪兽。【缺陷提示】仅依赖 GetLinkedGroup() 检查当前仍在场的连接区怪兽，召唤后立刻离场的怪兽会漏触发
function c97383507.spcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 / YGO396】仅用 e:GetHandler():GetLinkedGroup() 获取当前仍在连接区上的怪兽，未配合 GetLinkedZone() 与离场前的 GetPreviousSequence()/GetPreviousControler() 检查。影响：若怪兽特殊召唤至连接区后在进入时点前立刻离场（如彼岸怪兽自爆或同连锁被破坏/解放/除外），由于该怪兽已不在连接区，lg 不包含它，会导致①效果漏触发（参见 ygopro-scripts #1051）。正确思路：在 cfilter 中对仍在场且位置为 MZONE 的怪兽检查 lg 或当前区域位掩码，对已离场的怪兽结合 GetLinkedZone() 与离场前的控制者/序列位掩码进行判定。
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(c97383507.cfilter,1,nil,lg)
end
-- 定义①效果的特殊召唤对象筛选函数 spfilter1：等级4以下、「@火灵天星」（0x135）字段、且能以表侧表示特殊召唤到自己场上指定连接区 zone 的怪兽
function c97383507.spfilter1(c,e,tp,zone)
	return c:IsLevelBelow(4) and c:IsSetCard(0x135) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
-- 定义①效果的 target 函数 sptg1：获取此卡所连接区中属于自己主要怪兽区的位掩码 zone，在发动检测（chk==0）时检查自己场上是否有空位且墓地存在满足 spfilter1 的怪兽，并设置特殊召唤操作信息
function c97383507.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local zone=bit.band(e:GetHandler():GetLinkedZone(tp),0x1f)
	-- 发动条件检测：检查自己主要怪兽区是否存在至少1个可用空格（与下方区域筛选配合判定）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 且检查自己墓地是否存在至少1只满足 spfilter1（等级4以下、@火灵天星、可特召至连接区 zone）的怪兽
		and Duel.IsExistingMatchingCard(c97383507.spfilter1,tp,LOCATION_GRAVE,0,1,nil,e,tp,zone) end
	-- 登记当前连锁的操作信息：预计从自己墓地特殊召唤1只以上的怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- 定义①效果的处理函数 spop1：重新计算自己连接区的可用格子数 ft，若受青眼精灵龙影响则限制为1；获取墓地满足条件且不受王家长眠之谷影响的怪兽组，数量超过 ft 时由玩家选择 ft 只，然后逐只执行 SpecialSummonStep 并附加效果无效化效果，最后调用 SpecialSummonComplete 完成同时特殊召唤
function c97383507.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local zone=bit.band(c:GetLinkedZone(tp),0x1f)
	-- 计算自己主要怪兽区中属于此卡连接区位掩码 zone 的可用空格数量 ft
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)
	if zone==0 or ft<=0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 获取自己墓地中所有满足 spfilter1 且不受王家长眠之谷效果影响的怪兽卡片组 tg
	local tg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c97383507.spfilter1),tp,LOCATION_GRAVE,0,nil,e,tp,zone)
	local g=nil
	if tg:GetCount()>ft then
		-- 向自己发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		g=tg:Select(tp,ft,ft,nil)
	else
		g=tg
	end
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		while tc do
			-- 分步将怪兽 tc 以表侧表示特殊召唤到自己场上此卡所连接区 zone（暂不结算完成事件，配合后续统一完成）
			Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP,zone)
			-- 效果无效（给特殊召唤的怪兽附加 EFFECT_DISABLE，使怪兽自身效果无效）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			-- 效果无效（给特殊召唤的怪兽附加 EFFECT_DISABLE_EFFECT，使已发动的效果也无效化，直至离场或变成里侧）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
			tc=g:GetNext()
		end
		-- 完成所有 SpecialSummonStep 的特殊召唤流程，统一结算召唤成功事件
		Duel.SpecialSummonComplete()
	end
end
-- 定义②效果的特殊召唤对象筛选函数 spfilter2：电子界族、且能被此效果特殊召唤的怪兽
function c97383507.spfilter2(c,e,tp)
	return c:IsRace(RACE_CYBERSE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的 target 函数 sptg2：在发动检测（chk==0）时检查自己主要怪兽区有空位且墓地存在电子界族可特召怪兽，并设置特殊召唤操作信息
function c97383507.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己主要怪兽区是否存在至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 且检查自己墓地是否存在至少1只满足 spfilter2（电子界族、可特殊召唤）的怪兽
		and Duel.IsExistingMatchingCard(c97383507.spfilter2,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记当前连锁的操作信息：预计从自己墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- 定义②效果的处理函数 spop2：再次确认自己主要怪兽区有空位，从自己墓地选择1只不受王家长眠之谷影响的电子界族可特召怪兽并表侧表示特殊召唤
function c97383507.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己主要怪兽区已没有可用空格，则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只满足 spfilter2 且不受王家长眠之谷影响的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c97383507.spfilter2),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选择的怪兽组 g 以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
