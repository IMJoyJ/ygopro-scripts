--リインゼルム・ギリアカルマ
-- 效果：
-- 「龙之骸歌」降临
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡是已仪式召唤的场合，对方把场上·墓地的怪兽的效果发动时才能发动。那个发动无效。那之后，可以让对方的场上以及墓地的怪兽各1只回到卡组。这个效果选龙族怪兽的场合，这张卡的攻击力变成2倍。
-- ②：自己墓地有这张卡和光属性「轮回虫龙」怪兽存在的场合才能发动。这张卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：记录「龙之骸歌」卡名、启用仪式召唤苏生限制，并注册①（无效发动并可选弹回对方场上·墓地怪兽及翻倍攻击力）与②（墓地回收自身）两个效果
function s.initial_effect(c)
	-- 声明本卡卡文上记述了「龙之骸歌」（84788710）的卡名，供关联检索与检索条件判定使用
	aux.AddCodeList(c,84788710)
	c:EnableReviveLimit()
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡是已仪式召唤的场合，对方把场上·墓地的怪兽的效果发动时才能发动。那个发动无效。那之后，可以让对方的场上以及墓地的怪兽各1只回到卡组。这个效果选龙族怪兽的场合，这张卡的攻击力变成2倍。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动无效"
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_TODECK+CATEGORY_ATKCHANGE+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.negcon)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)
	-- ②：自己墓地有这张卡和光属性「轮回虫龙」怪兽存在的场合才能发动。这张卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"加入手卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动条件函数：自身为已仪式召唤且未被战斗破坏时，对方在场上或墓地发动怪兽效果且该连锁可被无效时可发动
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取触发连锁ev的发动位置（如场上、墓地等）
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_RITUAL) and not c:IsStatus(STATUS_BATTLE_DESTROYED)
		and ep==1-tp and loc&(LOCATION_ONFIELD+LOCATION_GRAVE)~=0
		-- 检查连锁发动的效果类型为怪兽效果，且该连锁的发动可以被无效
		and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
end
-- 定义①效果的发动检测与操作信息函数：无额外发动前提，声明无效对象为引发连锁的卡组eg
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明本次连锁包含使eg中1张卡的发动无效的操作信息
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 定义①效果弹回卡组的怪兽过滤函数：必须是可返回卡组的怪兽卡（注：函数名tdfiter虽少了个l，但定义与调用一致，不影响运行）
function s.tdfiter(c)
	return c:IsAbleToDeck() and c:IsType(TYPE_MONSTER)
end
-- 定义①效果选卡组合校验函数：选出的卡必须恰好包含1张怪兽区域的卡和1张墓地的卡
function s.gcheck(g)
	return g:FilterCount(Card.IsLocation,nil,LOCATION_MZONE)==1
		and g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)==1
end
-- 定义①效果的处理函数：先无效对方效果的发动，再询问是否从对方场上和墓地各选1只怪兽回到卡组；若选中龙族怪兽则在回卡组后使自身攻击力变成2倍
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方怪兽区域和墓地中可返回卡组且不受王家长眠之谷影响的怪兽组
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfiter),tp,0,LOCATION_MZONE+LOCATION_GRAVE,nil)
	-- 使对方连锁ev的发动无效，并检查候选怪兽组是否能选出场上与墓地各1只的2张组合
	if Duel.NegateActivation(ev) and g:CheckSubGroup(s.gcheck,2,2)
		-- 询问玩家是否要将对方场上和墓地的怪兽各1只返回卡组
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否选怪兽回到卡组？"
		-- 提示玩家选择要返回卡组的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local sg=g:SelectSubGroup(tp,s.gcheck,false,2,2)
		-- 检查选出的卡片组sg数量是否大于0。静态警告(YGO308)：SelectSubGroup在无匹配或取消时可能返回nil，直接调用sg:GetCount()有nil报错风险；此处因前文已通过g:CheckSubGroup(s.gcheck,2,2)且cancelable设为false，正常流程下不会返回nil，但仍建议改为if sg and sg:GetCount()>0 then做防御性判空
		if sg:GetCount()>0 then
			-- 为玩家选出的2张怪兽显示选择提示动画
			Duel.HintSelection(sg)
			-- 检查选出的2张怪兽中是否包含表侧表示的龙族怪兽（墓地怪兽在引擎中默认视作表侧，可正确匹配）
			local flag=sg:FilterCount(aux.AND(Card.IsFaceup,Card.IsRace),nil,RACE_DRAGON)>0
			-- 中断效果处理，使之后的回卡组操作与前面的无效处理视为不同时进行
			Duel.BreakEffect()
			-- 将选出的2张怪兽返回持有者卡组并洗牌
			Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
			if flag and c:IsRelateToChain() and c:IsFaceup() then
				-- 这个效果选龙族怪兽的场合，这张卡的攻击力变成2倍。
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_SET_ATTACK_FINAL)
				e1:SetValue(c:GetAttack()*2)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
				c:RegisterEffect(e1)
			end
		end
	end
end
-- 定义②效果的条件过滤函数：光属性「轮回虫龙」怪兽
function s.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsSetCard(0x1f3)
end
-- 定义②效果的发动条件函数：自己墓地存在除自身以外的光属性「轮回虫龙」怪兽
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地（排除自身）是否存在至少1张光属性「轮回虫龙」怪兽
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler())
end
-- 定义②效果的发动检测与操作信息函数：检查自身能否加入手卡并声明回收操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 声明本次连锁将这张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 定义②效果的处理函数：若自身仍与连锁相关且不受王家长眠之谷影响，则加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍与当前连锁相关，且不受王家长眠之谷等效果影响
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将这张卡加入持有者手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 将加入手卡的这张卡向对方玩家公开确认
		Duel.ConfirmCards(1-tp,c)
	end
end
