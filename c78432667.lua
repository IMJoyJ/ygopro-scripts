--百竜の交戦
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有「轮回虫龙」怪兽存在，怪兽的效果·魔法·陷阱卡发动时才能发动。那个发动无效。那之后，以下效果可以适用。
-- ●从自己的卡组·墓地把1只「轮回虫龙」怪兽加入手卡，自己场上1只昆虫族怪兽送去墓地。
-- ②：自己场上的「轮回虫龙」怪兽被战斗·效果破坏的场合，可以作为代替让墓地的这张卡回到卡组最下面。
local s,id,o=GetID()
-- 初始化「百龙的交战」的效果：注册①效果（发动反击无效发动并可选适用检索「轮回虫龙」怪兽与送墓昆虫族怪兽，每回合1次）与②效果（墓地代替自己场上「轮回虫龙」怪兽破坏而回卡组最下面，每回合1次）
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己场上有「轮回虫龙」怪兽存在，怪兽的效果·魔法·陷阱卡发动时才能发动。那个发动无效。那之后，以下效果可以适用。●从自己的卡组·墓地把1只「轮回虫龙」怪兽加入手卡，自己场上1只昆虫族怪兽送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_SEARCH+CATEGORY_GRAVE_ACTION+CATEGORY_TOHAND+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：自己场上的「轮回虫龙」怪兽被战斗·效果破坏的场合，可以作为代替让墓地的这张卡回到卡组最下面。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.reptg)
	e2:SetValue(s.repval)
	e2:SetOperation(s.repop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选表侧表示的「轮回虫龙」怪兽（用于确认自己怪兽区的存在条件）
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x1f3)
end
-- ①效果的发动条件判定：检查自己怪兽区是否存在表侧表示的「轮回虫龙」怪兽，且连锁对象为可被无效的怪兽效果或魔法·陷阱卡的发动
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自己怪兽区至少有1只表侧表示「轮回虫龙」怪兽，并且被连锁的效果发动可以被无效
	return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil) and Duel.IsChainNegatable(ev)
		and (re:IsActiveType(TYPE_MONSTER) or re:IsHasType(EFFECT_TYPE_ACTIVATE))
end
-- ①效果的目标设定（不取对象）：发动检查直接通过，并登记使连锁对象发动无效的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向引擎登记①效果将使被连锁的卡片或效果（eg）发动无效的预期操作信息
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 过滤函数：筛选自己场上表侧表示且可送去墓地的昆虫族怪兽
function s.tgfilter(c)
	return c:IsRace(RACE_INSECT) and c:IsAbleToGrave() and c:IsFaceup()
end
-- 过滤函数：筛选卡组或墓地中可加入手卡的「轮回虫龙」怪兽
function s.thfilter(c)
	return c:IsSetCard(0x1f3) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果的处理函数：先使对方的发动无效，若成功且自己卡组·墓地有「轮回虫龙」怪兽、场上也有可送墓的昆虫族怪兽并选择适用，则选1只「轮回虫龙」怪兽加入手卡，若成功加入手卡再选自己场上1只昆虫族怪兽送去墓地
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 使被连锁的怪兽效果或魔法·陷阱卡的发动无效，并判断是否无效成功
	if Duel.NegateActivation(ev) then
		-- 获取自己卡组与墓地中所有可加入手卡且不受王家长眠之谷影响的「轮回虫龙」怪兽
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
		-- 检查可加入手卡的「轮回虫龙」怪兽与自己怪兽区表侧表示可送墓的昆虫族怪兽是否均至少存在1只
		if g:GetCount()>0 and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_MZONE,0,1,nil)
			-- 询问控制者是否适用后续效果（把「轮回虫龙」怪兽加入手卡并把昆虫族怪兽送去墓地）
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否加入手卡？"
			-- 插入处理断点，使「发动无效」与「适用追加效果」视为不同时处理
			Duel.BreakEffect()
			-- 向控制者发送「请选择要加入手牌的卡」的界面选择提示
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将选中的「轮回虫龙」怪兽以效果加入手卡，并记录实际操作成功的数量
			local res=Duel.SendtoHand(sg,nil,REASON_EFFECT)
			-- 向对方玩家展示并确认通过效果加入手卡的「轮回虫龙」怪兽
			Duel.ConfirmCards(1-tp,sg)
			if res>0 and sg:IsExists(Card.IsLocation,1,nil,LOCATION_HAND) then
				-- 向控制者发送「请选择要送去墓地的卡」的界面选择提示
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
				-- 让控制者从自己怪兽区选择1只表侧表示的昆虫族怪兽准备送去墓地
				local tg=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
				-- 为所选的自己场上昆虫族怪兽显示选定提示动画
				Duel.HintSelection(tg)
				-- 以效果将选中的昆虫族怪兽送去墓地
				Duel.SendtoGrave(tg,REASON_EFFECT)
			end
		end
	end
end
-- ②效果的破坏代替过滤函数：筛选自己场上表侧表示、因战斗或效果将被破坏（且非已被代替破坏）的「轮回虫龙」怪兽
function s.repfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0x1f3) and c:IsType(TYPE_MONSTER)
		and c:IsOnField() and c:IsControler(tp) and c:IsReason(REASON_EFFECT+REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
-- ②效果的替代判定函数：在检查阶段确认墓地的这张卡能否回到卡组且不受王家长眠之谷影响，同时本次破坏事件中存在符合代替条件的「轮回虫龙」怪兽
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 确认墓地的这张卡可以回到卡组，且未受到王家长眠之谷等禁止墓地移动效果的影响
	if chk==0 then return c:IsAbleToDeck() and aux.NecroValleyFilter()(c)
		and eg:IsExists(s.repfilter,1,nil,tp) end
	-- 询问控制者是否使用墓地的「百龙的交战」发动破坏代替效果
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- 替代范围判定函数：确认具体每张即将被破坏的卡是否属于控制者场上满足条件的「轮回虫龙」怪兽
function s.repval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end
-- ②效果的替代执行函数：提示卡片发动，选中墓地的这张卡并使其回到持有者卡组最下面来代替破坏
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送卡片提示动画，告知双方因墓地的「百龙的交战」适用了破坏代替效果
	Duel.Hint(HINT_CARD,0,id)
	local c=e:GetHandler()
	-- 为墓地的这张卡显示被选中的提示动画
	Duel.HintSelection(Group.FromCards(c))
	-- 以效果将墓地的这张卡回到持有者的卡组最下面
	Duel.SendtoDeck(c,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
end
