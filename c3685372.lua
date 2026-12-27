--CX ギミック・パペット－ファナティクス・マキナ
-- 效果：
-- 9星怪兽×3
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合才能发动。从卡组把1张「人偶」陷阱卡加入手卡。
-- ②：把这张卡1个超量素材取除才能发动。从自己或对方的墓地把1只怪兽在对方场上守备表示特殊召唤。
-- ③：对方场上有怪兽特殊召唤的场合，以那之内的1只为对象才能发动。那只怪兽破坏，给与对方那个原本攻击力一半数值的伤害。
local s,id,o=GetID()
-- 注册混沌超量 机关傀儡-机械降临的粉丝狂热的超量召唤手续、复苏限制以及①②③三个效果
function s.initial_effect(c)
	-- 9星怪兽×3
	aux.AddXyzProcedure(c,nil,9,3)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合才能发动。从卡组把1张「傀儡」陷阱卡加入手卡。（这个卡名的①的效果1回合只能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：把这张卡1个超量素材取除才能发动。从自己或对方的墓地把1只怪兽在对方场上守备表示特殊召唤。（这个卡名的②的效果1回合只能使用1次。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"选双方墓地的怪兽在对方场上特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- 为本卡注册合并的延迟事件监听（EVENT_SPSUMMON_SUCCESS），使同一连锁内多次特殊召唤也只统一触发一次效果③
	local custom_code=aux.RegisterMergedDelayedEvent_ToSingleCard(c,id,EVENT_SPSUMMON_SUCCESS)
	-- ③：对方场上有怪兽特殊召唤的场合，以那之内的1只为对象才能发动。那只怪兽破坏，给与对方那个原本攻击力一半数值的伤害。（这个卡名的③的效果1回合只能使用1次。注：s.destg 第98行 Duel.Hint 第一参数写错，详见对应行注释）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"伤害"
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(custom_code)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+2*o)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- 过滤条件：「傀儡」（0x83）字段、陷阱卡且可以加入手卡的卡
function s.thfilter(c)
	return c:IsSetCard(0x83) and c:IsType(TYPE_TRAP) and c:IsAbleToHand()
end
-- 检查自己卡组是否存在可检索的「傀儡」陷阱卡，并登记加入手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张满足过滤条件的「傀儡」陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记当前连锁的加入手卡操作信息（预计从自己卡组把1张卡加入手卡）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果①的处理函数：从自己卡组选择1张「傀儡」陷阱卡加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送选择要加入手卡的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从自己卡组选择1张满足过滤条件的「傀儡」陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选的「傀儡」陷阱卡加入其持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家公开确认加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 效果②的发动代价：检查并取除这张卡的1个超量素材
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 过滤条件：可以由发动玩家在对方场上表侧守备表示特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE,1-tp)
end
-- 检查对方怪兽区是否有空位且双方墓地存在满足特殊召唤条件的怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方主要怪兽区是否至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 检查自己或对方墓地是否存在至少1只满足过滤条件的怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
	-- 向对方玩家提示发动玩家选择了效果②
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 登记当前连锁的特殊召唤操作信息（预计从双方墓地特殊召唤1只怪兽）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,PLAYER_ALL,LOCATION_GRAVE)
end
-- 效果②的处理函数：确认对方怪兽区仍有空位后，从双方墓地选择1只受王家长眠之谷过滤影响的怪兽在对方场上表侧守备表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时对方怪兽区已无空位则中止处理
	if Duel.GetLocationCount(1-tp,LOCATION_MZONE)==0 then return end
	-- 向发动玩家发送选择要特殊召唤的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家从双方墓地选择1只可特殊召唤且未被王家长眠之谷等效果阻止的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽在对方场上以表侧守备表示特殊召唤
		Duel.SpecialSummon(g,0,tp,1-tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- 过滤条件：位于怪兽区、当前控制者为对方且可成为本效果对象的怪兽
function s.desfilter(c,tp,e)
	return c:IsLocation(LOCATION_MZONE) and c:IsControler(1-tp) and c:IsCanBeEffectTarget(e)
end
-- 效果③的发动条件：合并事件中特殊召唤的怪兽里存在至少1只对方场上的怪兽
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsControler,1,nil,1-tp)
end
-- 检查并选择效果③的对象（特殊召唤的对方怪兽中的1只；仅1只时自动设对象，多只时手动选择），并登记破坏及可能的伤害操作信息（注：第98行 Duel.Hint 第一参数有误）
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local g=eg:Filter(s.desfilter,nil,tp,e)
	if chkc then return g:IsContains(chkc) end
	if chk==0 then return #g>0 end
	local sg
	if g:GetCount()==1 then
		sg=g:Clone()
		-- 仅1只符合条件时直接将该怪兽设置为本连锁的对象
		Duel.SetTargetCard(sg)
	else
		-- 【真实缺陷 / YGO101】Duel.Hint 第1参数误写成 HINTMSG_DESTROY（502），此处应为 HINT_SELECTMSG（3）。在 ocgcore libduel.cpp:3773-3778 中，htype!=HINT_SELECTMSG 不仅不会记录 last_select_hint，且 write_buffer8(502) 会截断为 246(0xF6) 发出无效消息类型，导致同时特召2只以上对方怪兽手动选对象时客户端无法正常显示“请选择要破坏的卡”提示。应改为 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)。
		Duel.Hint(HINTMSG_DESTROY,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让发动玩家从符合条件的特殊召唤怪兽组 g 中选择1只作为效果对象
		sg=Duel.SelectTarget(tp,aux.IsInGroup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,g)
	end
	-- 登记当前连锁的破坏操作信息（预计破坏所选的1只怪兽）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,1,0,0)
	if sg:GetFirst():IsFaceup() and math.max(0,sg:GetFirst():GetTextAttack())>0 then
		-- 若对象表侧表示且卡面原本攻击力大于0，则登记给与对方效果伤害的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
	end
end
-- 效果③的处理函数：若对象仍与本效果有联系且为怪兽并破坏成功，则按其卡面原本攻击力（负值/问号按0计）的一半向下取整给与对方效果伤害
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁中指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查对象仍与本效果有联系、仍为怪兽类型，且成功将其以效果破坏
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		local atk=math.max(0,tc:GetTextAttack())
		if atk>0 then
			-- 给与对方玩家该怪兽原本攻击力一半数值（向下取整）的效果伤害
			Duel.Damage(1-tp,math.floor(atk/2),REASON_EFFECT)
		end
	end
end
