--E・HERO エアーマン
-- 效果：
-- ①：这张卡召唤·特殊召唤时，可以从以下效果选择1个发动。
-- ●把最多有自己场上的其他的「英雄」怪兽数量的场上的魔法·陷阱卡破坏。
-- ●从卡组把1只「英雄」怪兽加入手卡。
function c40044918.initial_effect(c)
	-- 对应卡片效果原文：①：这张卡召唤·特殊召唤时，可以从以下效果选择1个发动。●把最多有自己场上的其他的「英雄」怪兽数量的场上的魔法·陷阱卡破坏。●从卡组把1只「英雄」怪兽加入手卡。注册召唤成功时的选发诱发效果e1（可在伤害步骤发动），并克隆给特殊召唤成功时。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(40044918,0))  --"选择一个效果发动"
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c40044918.tg)
	e1:SetOperation(c40044918.op)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
end
-- 定义己方「英雄」怪兽计数过滤函数ctfilter：筛选表侧表示的「英雄」（0x8）怪兽。
function c40044918.ctfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x8)
end
-- 定义检索过滤函数schfilter：筛选卡组中可加入手卡的「英雄」（0x8）怪兽。
function c40044918.schfilter(c)
	return c:IsSetCard(0x8) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 定义破坏过滤函数desfilter：筛选场上的魔法·陷阱卡。
function c40044918.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 效果发动检查与选项选择函数tg：在chk==0时检查「破坏魔陷」与「检索英雄」两个分支是否可用并存入Label；发动时若两者均可用则由玩家选择，仅1项可用则提示并确认该分支，然后设置对应Category与操作信息。
function c40044918.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		-- 计算自己场上除本卡以外的表侧表示「英雄」怪兽数量ct（此处在chk==0发动判定阶段，本卡必定在场上，直接排除c符合预期）。
		local ct=Duel.GetMatchingGroupCount(c40044918.ctfilter,tp,LOCATION_MZONE,0,c)
		local sel=0
		-- 若自己场上存在其他「英雄」怪兽且双方场上存在至少1张魔陷卡，则将sel的破坏分支标记位加1。
		if ct>0 and Duel.IsExistingMatchingCard(c40044918.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then sel=sel+1 end
		-- 若己方卡组中存在可加入手卡的「英雄」怪兽，则将sel的检索分支标记位加2。
		if Duel.IsExistingMatchingCard(c40044918.schfilter,tp,LOCATION_DECK,0,1,nil) then sel=sel+2 end
		e:SetLabel(sel)
		return sel~=0
	end
	local sel=e:GetLabel()
	if sel==3 then
		-- 向己方玩家发送提示信息「选择一个效果发动」。
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(40044918,0))  --"选择一个效果发动"
		-- 两个分支均可用（sel==3）时，让玩家在「破坏魔法·陷阱卡」与「检索「英雄」怪兽」间选择1项，并将返回值+1记为sel（1或2）。
		sel=Duel.SelectOption(tp,aux.Stringid(40044918,1),aux.Stringid(40044918,2))+1  --"魔法·陷阱卡破坏/「英雄」怪兽加入手卡"
	elseif sel==1 then
		-- 仅破坏分支可用（sel==1）时，显示单一选项确认发动破坏效果。
		Duel.SelectOption(tp,aux.Stringid(40044918,1))  --"魔法·陷阱卡破坏"
	else
		-- 仅检索分支可用（sel==2）时，显示单一选项确认发动检索效果。
		Duel.SelectOption(tp,aux.Stringid(40044918,2))  --"「英雄」怪兽加入手卡"
	end
	e:SetLabel(sel)
	if sel==1 then
		-- 获取双方场上所有魔法·陷阱卡的卡片组g。
		local g=Duel.GetMatchingGroup(c40044918.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		e:SetCategory(CATEGORY_DESTROY)
		-- 登记破坏分支的操作信息：预计破坏场上魔法·陷阱卡（至少1张）。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	else
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		-- 登记检索分支的操作信息：预计从己方卡组把1张卡加入手卡。
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	end
end
-- 效果处理函数op：根据Label记录的sel执行破坏或检索处理。【缺陷/YGO345】第61行重新计算其他「英雄」怪兽数量时直接排除了c而未校验IsRelateToEffect，若本卡连锁中离场再回场应被视为别卡并计入数量，应改用aux.ExceptThisCard(e)。
function c40044918.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sel=e:GetLabel()
	if sel==1 then
		-- 【缺陷/YGO345】处理时计算己方场上其他「英雄」怪兽数量直接传入c作为排除对象且未校验c:IsRelateToEffect(e)；若「元素英雄 天空侠」在连锁中被离场又重新回到自己场上，按规则应视为另一张卡并计入数量，直接排除c会导致最大破坏数量少算1张。应改用aux.ExceptThisCard(e)。
		local ct=Duel.GetMatchingGroupCount(c40044918.ctfilter,tp,LOCATION_MZONE,0,c)
		-- 获取处理时双方场上所有的魔法·陷阱卡卡片组g。
		local g=Duel.GetMatchingGroup(c40044918.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		if ct>0 and g:GetCount()>0 then
			-- 向己方玩家发送提示信息「请选择要破坏的卡」。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local dg=g:Select(tp,1,ct,nil)
			-- 手动播放所选要破坏的魔法·陷阱卡组dg的提示动画。
			Duel.HintSelection(dg)
			-- 以效果为原因将所选的魔法·陷阱卡组dg破坏。
			Duel.Destroy(dg,REASON_EFFECT)
		end
	else
		-- 向己方玩家发送提示信息「请选择要加入手牌的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 从己方卡组选择1只满足schfilter条件的「英雄」怪兽加入手卡。
		local g=Duel.SelectMatchingCard(tp,c40044918.schfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			-- 将所选「英雄」怪兽以效果为原因加入己方手卡。
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方玩家展示刚加入手卡的「英雄」怪兽。
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
