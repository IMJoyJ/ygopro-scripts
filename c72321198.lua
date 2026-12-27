--アルカナフォースⅩⅡ－THE HANGED MAN
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：卡的效果发动时，把手卡的这张卡给对方观看才能发动。从手卡把1只「秘仪之力」怪兽守备表示特殊召唤。
-- ②：这张卡召唤·反转召唤·特殊召唤的场合发动。进行1次投掷硬币，那个里表的以下效果适用。
-- ●表：自己场上1只怪兽破坏，自己受到那个原本攻击力数值的伤害。
-- ●里：对方场上1只怪兽破坏，给与对方那个原本攻击力数值的伤害。
local s,id,o=GetID()
-- 注册卡片初始效果：①手卡二速展示自身特召「秘仪之力」；②召唤·反转召唤·特殊召唤成功时必发投币破坏怪兽并造成原本攻击力伤害
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：卡的效果发动时，把手卡的这张卡给对方观看才能发动。从手卡把1只「秘仪之力」怪兽守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·反转召唤·特殊召唤的场合发动。进行1次投掷硬币，那个里表的以下效果适用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"硬币效果"
	e2:SetCategory(CATEGORY_COIN+CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(s.cointg)
	e2:SetOperation(s.coinop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e4)
end
-- ①效果发动代价：检查手卡中的这张卡是否未处于公开状态（合法惯用法：手卡发动时引擎会自动向对方公开该卡，无需显式调用 ConfirmCards）
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- ①效果特召过滤函数：卡名含有「秘仪之力」（0x5）且能以表侧守备表示特殊召唤
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x5) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果发动前检查与操作信息设置：确认怪兽区有空位且手卡存在可特召的「秘仪之力」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查己方主要怪兽区是否存在空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方手卡是否存在至少1只满足 spfilter 的「秘仪之力」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置特殊召唤操作信息：预计从己方手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ①效果处理：确认怪兽区空位后，从手卡选1只「秘仪之力」怪兽，洗切手卡并表侧守备表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 发送提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从手卡选择1只满足 spfilter 的「秘仪之力」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 洗切己方手卡
		Duel.ShuffleHand(tp)
		-- 将选中的怪兽表侧守备表示特殊召唤到己方场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- ②效果发动前检查与操作信息设置：必发效果始终可发动，登记投币与（双方场上均有怪兽时的）破坏操作信息
function s.cointg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置投币操作信息：由己方玩家投掷1次硬币
	Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,1)
	-- 判断己方场上是否存在至少1只怪兽
	if Duel.GetMatchingGroupCount(aux.TRUE,tp,LOCATION_MZONE,0,nil)>0
		-- 且对方场上是否存在至少1只怪兽
		and Duel.GetMatchingGroupCount(aux.TRUE,tp,0,LOCATION_MZONE,nil)>0 then
		-- 获取双方场上的所有怪兽作为可能被破坏的候选卡片组 dg
		local dg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		-- 设置破坏操作信息：预计破坏 dg 中的1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,1,0,0)
	end
end
-- ②效果处理：若有「光之结界」生效则直接选表/里适用，否则投掷1次硬币；表则破坏己方1只怪兽并自伤其原本攻击力，里则破坏对方1只怪兽并伤害对方其原本攻击力
function s.coinop(e,tp,eg,ep,ev,re,r,rp)
	local res=-1
	-- 检测【光之结界】(73206827)的效果是否生效中。若在生效中，自己的「秘仪之力」怪兽的召唤·反转召唤·特殊召唤时发动的效果不进行投掷硬币而选里表的其中1个适用。
	if Duel.IsPlayerAffectedByEffect(tp,73206827) then
		-- 判断己方场上是否存在怪兽（用于光之结界下判定表侧效果是否可选）
		local b1=Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_MZONE,0,1,nil)
		-- 判断对方场上是否存在怪兽（用于光之结界下判定里侧效果是否可选）
		local b2=Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil)
		if b1 and not b2 then
			-- 仅己方场上有怪兽时，向对方提示己方适用表侧效果
			Duel.Hint(HINT_OPSELECTED,1-tp,SELECT_HEADS)
			res=1
		end
		if b2 and not b1 then
			-- 仅对方场上有怪兽时，向对方提示己方适用里侧效果
			Duel.Hint(HINT_OPSELECTED,1-tp,SELECT_TAILS)
			res=0
		end
		if b1 and b2 then
			-- 双方场上均有怪兽时，由己方选择适用表侧或里侧效果
			res=aux.SelectFromOptions(tp,
				{b1,SELECT_HEADS,1},
				{b2,SELECT_TAILS,0})
		end
	else
		-- 无「光之结界」影响时，由己方投掷1次硬币决定表（1）或里（0）
		res=Duel.TossCoin(tp,1)
	end
	if res==1 then
		-- 发送提示消息：请选择要破坏的卡（表侧效果）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让己方从自己场上选择1只怪兽
		local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_MZONE,0,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			-- 显示选中的己方怪兽被选定的动画提示
			Duel.HintSelection(g)
			-- 调用 aux.covcheck 检查该怪兽离开场上后是否应计算原本攻击力（原本是怪兽卡或自身特召的陷阱怪兽返回 true）
			local flag=aux.covcheck(tc)
			-- 以效果原因破坏选中的己方怪兽，若破坏成功、允许计算原本攻击力且其原本攻击力大于0，则继续造成伤害
			if Duel.Destroy(tc,REASON_EFFECT)~=0 and flag and tc:GetTextAttack()>0 then
				-- 以效果原因给予自己该怪兽原本攻击力数值的伤害
				Duel.Damage(tp,tc:GetTextAttack(),REASON_EFFECT)
			end
		end
	elseif res==0 then
		-- 发送提示消息：请选择要破坏的卡（里侧效果）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让己方从对方场上选择1只怪兽
		local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
		local tc=g:GetFirst()
		if tc then
			-- 显示选中的对方怪兽被选定的动画提示
			Duel.HintSelection(g)
			-- 调用 aux.covcheck 检查该怪兽离开场上后是否应计算原本攻击力（原本是怪兽卡或自身特召的陷阱怪兽返回 true）
			local flag=aux.covcheck(tc)
			-- 以效果原因破坏选中的对方怪兽，若破坏成功、允许计算原本攻击力且其原本攻击力大于0，则继续造成伤害
			if Duel.Destroy(tc,REASON_EFFECT)~=0 and flag and tc:GetTextAttack()>0 then
				-- 以效果原因给予对方该怪兽原本攻击力数值的伤害
				Duel.Damage(1-tp,tc:GetTextAttack(),REASON_EFFECT)
			end
		end
	end
end
