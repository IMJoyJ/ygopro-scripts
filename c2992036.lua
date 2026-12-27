--根絶の機皇神
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己墓地3只「机皇」怪兽为对象才能发动（同名卡最多1张）。那些怪兽加入手卡或无视召唤条件特殊召唤。这张卡的发动后，直到下次的自己回合的结束时自己不是机械族怪兽不能特殊召唤。
-- ②：自己场上有「机皇神」怪兽存在的场合，把墓地的这张卡除外才能发动。选对方场上1只同调怪兽破坏，给与对方那个原本攻击力数值的伤害。
function c2992036.initial_effect(c)
	-- ①：以自己墓地3只「机皇」怪兽为对象才能发动（同名卡最多1张）。那些怪兽加入手卡或无视召唤条件特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(2992036,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,2992036)
	e1:SetTarget(c2992036.target)
	e1:SetOperation(c2992036.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上有「机皇神」怪兽存在的场合，把墓地的这张卡除外才能发动。选对方场上1只同调怪兽破坏，给与对方那个原本攻击力数值的伤害。（注意：此处存在严重的复制粘贴漏改变量名缺陷，见id=3）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(2992036,1))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	-- [确认严重真缺陷 / YGO324] 此处正在配置②效果 e2，却误写成 e1:SetCountLimit(1,2992037)！这直接覆盖了①效果 e1 在第14行设置的 SetCountLimit(1,2992036)（使①效果的卡名一回合一次错用 2992037），同时导致②效果 e2 完全失去了“1回合1次”的发动次数限制，实战中墓地多张或被回收后可在同一回合多次发动②效果。正确写法应改为 e2:SetCountLimit(1,2992037)。
	e1:SetCountLimit(1,2992037)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCondition(c2992036.descon)
	-- 设置②效果的发动代价为将墓地的这张卡自身除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c2992036.destg)
	e2:SetOperation(c2992036.desop)
	c:RegisterEffect(e2)
end
-- 定义①效果的对象筛选函数：筛选能作为对象且可加入手卡或可无视召唤条件特殊召唤的「机皇」怪兽。
function c2992036.filter(c,e,tp)
	return c:IsSetCard(0x13) and c:IsType(TYPE_MONSTER) and c:IsCanBeEffectTarget(e)
		and (c:IsAbleToHand() or c:IsCanBeSpecialSummoned(e,0,tp,true,false))
end
-- 定义3张对象的子集校验函数：要求3只怪兽卡名互不相同，且全部都能加入手卡，或者全部都能特殊召唤（需满足怪兽区空位数及不受青眼精灵龙限制）。
function c2992036.fselect(g,e,tp)
	-- 获取自己场上可用的怪兽区数量。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local ct1=g:FilterCount(Card.IsAbleToHand,nil)
	local ct2=g:FilterCount(Card.IsCanBeSpecialSummoned,nil,e,0,tp,true,false)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	return (ct1==#g or ct2==#g and ct2<=ft and not Duel.IsPlayerAffectedByEffect(tp,59822133)) and aux.dncheck(g)
end
-- 定义①效果的目标函数：检查墓地能否选出符合fselect条件的3只不同名「机皇」怪兽，并设为连锁对象。
function c2992036.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己墓地中所有满足filter条件的「机皇」怪兽。
	local g=Duel.GetMatchingGroup(c2992036.filter,tp,LOCATION_GRAVE,0,nil,e,tp)
	if chkc then return false end
	if chk==0 then return g:CheckSubGroup(c2992036.fselect,3,3,e,tp) end
	-- 向发动方提示“请选择效果的对象”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	local tg=g:SelectSubGroup(tp,c2992036.fselect,false,3,3,e,tp)
	-- 将选出的3只「机皇」怪兽设置为当前连锁的对象。
	Duel.SetTargetCard(tg)
end
-- 定义①效果的处理函数：校验王家长眠之谷后，让玩家选择将对象全部加入手卡或全部无视召唤条件特殊召唤，并施加后续机械族特殊召唤限制。
function c2992036.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁对象中过滤出仍与本效果保持联系的怪兽。
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 检测对象是否受到王家长眠之谷影响；若受影响且可被无效则自动无效本效果并返回。
	if aux.NecroValleyNegateCheck(tg) then return end
	if tg:GetCount()>0 then
		-- 重新获取当前自己场上可用的怪兽区数量。
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		local b1=tg:FilterCount(Card.IsAbleToHand,nil)==#tg
		local ct=tg:FilterCount(Card.IsCanBeSpecialSummoned,nil,e,0,tp,true,false)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		local b2=ct==#tg and ft>=ct and (ct==1 or not Duel.IsPlayerAffectedByEffect(tp,59822133))
		local opt=-1
		if b1 and not b2 then
			-- 仅满足全部加入手卡条件时，提示玩家选择“加入手卡”（系统文本1190）。
			opt=Duel.SelectOption(tp,1190)
		elseif not b1 and b2 then
			-- 仅满足全部特殊召唤条件时，提示玩家选择“特殊召唤”（系统文本1152）并将返回值映射为1。
			opt=Duel.SelectOption(tp,1152)+1
		elseif b1 and b2 then
			-- 同时满足加入手卡与特殊召唤条件时，让玩家在两者之间择一。
			opt=Duel.SelectOption(tp,1190,1152)
		end
		if opt==0 then
			-- 以效果原因将对象怪兽全部加入持有者手卡。
			Duel.SendtoHand(tg,nil,REASON_EFFECT)
		elseif opt==1 then
			-- 以效果原因无视召唤条件将对象怪兽全部表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(tg,0,tp,tp,true,false,POS_FACEUP)
		end
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡的发动后，直到下次的自己回合的结束时自己不是机械族怪兽不能特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetTarget(c2992036.splimit)
		-- 判断当前是否为自己回合，以确定自肃持续到第2个自己回合结束时还是下个自己回合结束时。
		if Duel.GetTurnPlayer()==tp then
			e1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN,2)
		else
			e1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN,1)
		end
		-- 向玩家tp注册特殊召唤种族限制的全局效果e1。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 定义特殊召唤限制过滤函数：禁止特殊召唤机械族以外的怪兽。
function c2992036.splimit(e,c)
	return not c:IsRace(RACE_MACHINE)
end
-- 定义②效果的条件筛选函数：筛选表侧表示的「机皇神」怪兽。
function c2992036.confilter(c)
	return c:IsFaceup() and c:IsSetCard(0x5013)
end
-- 定义②效果的发动条件函数：检查自己怪兽区存在表侧表示的「机皇神」怪兽。
function c2992036.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上是否存在至少1只表侧表示的「机皇神」怪兽。
	return Duel.IsExistingMatchingCard(c2992036.confilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 定义②效果的破坏筛选函数：筛选表侧表示的同调怪兽。
function c2992036.desfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO)
end
-- 定义②效果的目标函数：检查对方怪兽区存在表侧表示同调怪兽，并设置破坏与伤害的操作信息。
function c2992036.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方怪兽区所有表侧表示的同调怪兽。
	local g=Duel.GetMatchingGroup(c2992036.desfilter,tp,0,LOCATION_MZONE,nil)
	if chk==0 then return g:GetCount()>0 end
	-- 设置破坏（CATEGORY_DESTROY）的操作信息，数量为1。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置伤害（CATEGORY_DAMAGE）的操作信息，对象玩家为对方。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end
-- 定义②效果的处理函数：选对方1只表侧同调怪兽破坏，破坏成功且其原本攻击力大于0时给予对方等值伤害。
function c2992036.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动方提示“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让发动方从对方怪兽区不取对象选择1只表侧表示的同调怪兽。
	local g=Duel.SelectMatchingCard(tp,c2992036.desfilter,tp,0,LOCATION_MZONE,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 显示选中该怪兽的提示动画。
		Duel.HintSelection(g)
		-- 以效果原因破坏选中的同调怪兽，并判断是否成功破坏。
		if Duel.Destroy(tc,REASON_EFFECT)~=0 then
			local atk=tc:GetBaseAttack()
			if atk>0 then
				-- 以效果原因给与对方该怪兽原本攻击力数值的伤害。
				Duel.Damage(1-tp,atk,REASON_EFFECT)
			end
		end
	end
end
