--リインゼルム・ギリアカルマ
-- 效果：
-- 「龙之骸歌」降临
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡是已仪式召唤的场合，对方把场上·墓地的怪兽的效果发动时才能发动。那个发动无效。那之后，可以让对方的场上以及墓地的怪兽各1只回到卡组。这个效果选龙族怪兽的场合，这张卡的攻击力变成2倍。
-- ②：自己墓地有这张卡和光属性「轮回虫龙」怪兽存在的场合才能发动。这张卡加入手卡。
local s,id,o=GetID()
-- 初始化「轮回虫龙·铜身三戟龙」的卡片属性与效果：记录卡名「龙之骸歌」、启用苏生限制，并注册①效果（怪兽区诱发即时无效发动并回卡组及攻击力翻倍，每回合1次）与②效果（墓地起动回收自身回手卡，每回合1次）
function s.initial_effect(c)
	-- 记录这张卡的效果文本上记述了「龙之骸歌」（卡号84788710）这一卡名，使其能被相关支援卡检索或参照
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
	-- 这个卡名的①②的效果1回合各能使用1次。②：自己墓地有这张卡和光属性「轮回虫龙」怪兽存在的场合才能发动。这张卡加入手卡。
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
-- ①效果的发动条件判定：检查这张卡是否为已仪式召唤且未处于战斗破坏待送墓状态，以及对方是否在场上或墓地发动了可被无效的怪兽效果
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁编号为 ev 的效果发动时的所在位置信息
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_RITUAL) and not c:IsStatus(STATUS_BATTLE_DESTROYED)
		and ep==1-tp and loc&(LOCATION_ONFIELD+LOCATION_GRAVE)~=0
		-- 确认触发连锁的效果属于怪兽效果，且该连锁的发动可以被无效
		and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
end
-- ①效果的目标设定（不取对象）：在发动检查时直接通过，并登记使连锁对象无效的操作信息
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向引擎登记①效果将使被连锁发动的怪兽效果（eg）无效的预期操作信息
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 过滤能够回到卡组的怪兽卡（用于挑选对方场上及墓地中可返回卡组的怪兽）
function s.tdfiter(c)
	return c:IsAbleToDeck() and c:IsType(TYPE_MONSTER)
end
-- 组合检验函数：检查所选卡片组是否恰好包含1只怪兽区的卡和1只墓地的卡
function s.gcheck(g)
	return g:FilterCount(Card.IsLocation,nil,LOCATION_MZONE)==1
		and g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)==1
end
-- ①效果的处理函数：先使对方的怪兽效果发动无效，若对方场上与墓地存在可返回卡组的怪兽各1只且自己选择适用，则各选1只洗回卡组；若其中包含表侧表示（或墓地公开）的龙族怪兽，则使自身攻击力变成2倍
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方怪兽区与墓地中所有满足「可回到卡组的怪兽」条件且不受王家长眠之谷影响的卡片组
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfiter),tp,0,LOCATION_MZONE+LOCATION_GRAVE,nil)
	-- 使对方的发动无效；若成功无效，再检查待选卡组中是否存在「对方场上与墓地怪兽各1只」的合法子集
	if Duel.NegateActivation(ev) and g:CheckSubGroup(s.gcheck,2,2)
		-- 询问控制者是否选择适用后续效果，让对方的场上以及墓地的怪兽各1只回到卡组
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否选怪兽回到卡组？"
		-- 向控制者发送「请选择要返回卡组的卡」的界面选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local sg=g:SelectSubGroup(tp,s.gcheck,false,2,2)
		if sg:GetCount()>0 then
			-- 为所选的对方场上及墓地怪兽显示选定提示动画
			Duel.HintSelection(sg)
			-- 在返回卡组前记录所选卡片组中是否存在表侧表示的龙族怪兽（作为后续攻击力翻倍的判定依据）
			local flag=sg:FilterCount(aux.AND(Card.IsFaceup,Card.IsRace),nil,RACE_DRAGON)>0
			-- 插入处理断点，使「无效发动」与「回到卡组」视为不同时处理
			Duel.BreakEffect()
			-- 将所选的对方场上与墓地怪兽各1只以效果洗回持有者的卡组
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
-- 过滤光属性的「轮回虫龙」怪兽（用于检查自己墓地是否存在除自身外的此类怪兽）
function s.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsSetCard(0x1f3)
end
-- ②效果的发动条件判定：检查自己墓地是否存在这张卡以外的光属性「轮回虫龙」怪兽
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定除自身（e:GetHandler()）外，自己墓地是否至少存在1只光属性「轮回虫龙」怪兽
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler())
end
-- ②效果的目标设定：检查墓地的这张卡能否加入手卡，并登记将自身加入手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 向引擎登记②效果将把墓地的这张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ②效果的处理函数：若这张卡仍在墓地且与当前连锁关联并可通过王家长眠之谷检查，则将其加入手卡并向对方展示确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认墓地的这张卡仍与当前效果关联，且未受到王家长眠之谷等禁止墓地移动效果的阻碍
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 以效果将墓地的这张卡加入持有者的手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方玩家展示并确认因效果加入手卡的这张卡
		Duel.ConfirmCards(1-tp,c)
	end
end
