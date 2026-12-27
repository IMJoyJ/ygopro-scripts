--ライゼオル・デュオドライブ
-- 效果：
-- 4星怪兽×2只以上
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合才能发动。把自己墓地1只「雷火沸动」怪兽作为这张卡的超量素材。
-- ②：让自己场上的怪兽的攻击力上升并让对方场上的怪兽的攻击力下降这张卡的超量素材数量×100。
-- ③：自己主要阶段才能发动。自己场上2个超量素材取除，从卡组把2张「雷火沸动」卡加入手卡（同名卡最多1张）。
local s,id,o=GetID()
-- 初始化卡片效果：注册4星怪兽×2只以上的超量召唤手续及苏生限制，并注册①特殊召唤成功时补充超量素材、②根据超量素材数量调整双方怪兽攻击力、③取除2个超量素材检索2张不同名「雷火沸动」卡的效果。
function s.initial_effect(c)
	-- 注册超量召唤手续：需要2只以上（最多99只）4星怪兽作为超量素材。
	aux.AddXyzProcedure(c,nil,4,2,nil,nil,99)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合才能发动。把自己墓地1只「雷火沸动」怪兽作为这张卡的超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"获取超量素材"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.mttg)
	e1:SetOperation(s.mtop)
	c:RegisterEffect(e1)
	-- ②：让自己场上的怪兽的攻击力上升并让对方场上的怪兽的攻击力下降这张卡的超量素材数量×100。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetValue(s.val1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetValue(s.val2)
	c:RegisterEffect(e3)
	-- ③：自己主要阶段才能发动。自己场上2个超量素材取除，从卡组把2张「雷火沸动」卡加入手卡（同名卡最多1张）。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"检索效果"
	e4:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o)
	e4:SetTarget(s.thtg)
	e4:SetOperation(s.thop)
	c:RegisterEffect(e4)
end
-- 过滤墓地中可作为超量素材且不受当前效果免疫影响的「雷火沸动」怪兽。
function s.mtfilter(c,e)
	return c:IsSetCard(0x1be) and c:IsType(TYPE_MONSTER)
		and c:IsCanOverlay() and not (e and c:IsImmuneToEffect(e))
end
-- ①效果的发动检测函数：确认自身仍为超量怪兽且自己墓地存在满足mtfilter的「雷火沸动」怪兽。
function s.mttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsType(TYPE_XYZ)
		-- 检查自己墓地是否至少存在1只满足mtfilter的「雷火沸动」怪兽。
		and Duel.IsExistingMatchingCard(s.mtfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向对方玩家提示发动方选择了①效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- [真实缺陷/YGO384] SetOperationInfo的第6参数(target_param)误写为0而非LOCATION_GRAVE（且第5参数target_player也写成0而非tp）；全库仅王家长眠之谷(c47355498)读取CATEGORY_LEAVE_GRAVE并严格校验第6参数==LOCATION_GRAVE，此处写法导致王谷连锁无效检测无法命中（属于死代码），应改为Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,0,0)
end
-- ①效果的处理函数：若自身仍与效果关联，则从自己墓地（应用王家长眠之谷过滤器）选1只「雷火沸动」怪兽叠放为自身的超量素材。
function s.mtop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 向发动方显示提示信息“请选择要作为超量素材的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 让发动方从自己墓地（受王家长眠之谷限制）选择1只满足mtfilter的「雷火沸动」怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.mtfilter),tp,LOCATION_GRAVE,0,1,1,nil,e)
	if g:GetCount()>0 then
		-- 将选中的怪兽作为这张卡的超量素材叠放在下面。
		Duel.Overlay(c,g)
	end
end
-- 计算②效果己方怪兽的攻击力加成：这张卡的超量素材数量×100。
function s.val1(e,c)
	return e:GetHandler():GetOverlayCount()*100
end
-- 计算②效果对方怪兽的攻击力减益：这张卡的超量素材数量×(-100)。
function s.val2(e,c)
	return e:GetHandler():GetOverlayCount()*(-100)
end
-- 过滤卡组中可以加入手卡的「雷火沸动」卡。
function s.thfilter(c)
	return c:IsSetCard(0x1be) and c:IsAbleToHand()
end
-- ③效果的发动检测函数：获取卡组中满足thfilter的卡，检查自己场上能否以效果取除2个超量素材且卡组至少有2种不同卡名的「雷火沸动」卡。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己卡组中所有可以加入手卡的「雷火沸动」卡。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	-- 检查自己场上是否至少有2个超量素材可以因效果取除。
	if chk==0 then return Duel.CheckRemoveOverlayCard(tp,1,0,2,REASON_EFFECT)
		and g:GetClassCount(Card.GetCode)>=2 end
	-- 向对方玩家提示发动方选择了③效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置操作信息：预计从自己卡组将2张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end
-- ③效果的处理函数：以效果取除自己场上2个超量素材后，若卡组仍有至少2种不同卡名的「雷火沸动」卡，则选择2张不同卡名的卡加入手卡并给对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取自己卡组中所有可以加入手卡的「雷火沸动」卡。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	-- 从自己场上以效果取除2个超量素材，并确认成功取除了2个。
	if Duel.RemoveOverlayCard(tp,1,0,2,2,REASON_EFFECT)~=0
		and g:GetClassCount(Card.GetCode)>=2 then
		-- 向发动方显示提示信息“请选择要加入手牌的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让发动方使用aux.dncheck（卡名各不相同）从g中选择2张不同卡名的「雷火沸动」卡。
		local tg=g:SelectSubGroup(tp,aux.dncheck,false,2,2)
		if tg then
			-- 将选中的2张卡加入发动方手卡。
			Duel.SendtoHand(tg,nil,REASON_EFFECT)
			-- 向对方玩家确认加入手卡的2张「雷火沸动」卡。
			Duel.ConfirmCards(1-tp,tg)
		end
	end
end
