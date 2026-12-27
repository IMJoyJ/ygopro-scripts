--めぐり－Ai－
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：把手卡·额外卡组1只攻击力2300的电子界族怪兽给对方观看，把持有和那只怪兽相同属性的1只「@火灵天星」怪兽从卡组加入手卡。发动后，这个回合中自己对这个效果给人观看的怪兽或者那些同名怪兽的特殊召唤没有成功的场合，结束阶段让自己受到2300伤害。这张卡的发动后，直到回合结束时自己不能把电子界族以外的怪兽的效果发动。
function c6552971.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：把手卡·额外卡组1只攻击力2300的电子界族怪兽给对方观看，把持有和那只怪兽相同属性的1只「@火灵天星」怪兽从卡组加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,6552971+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c6552971.target)
	e1:SetOperation(c6552971.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选手卡或额外卡组中未公开的、攻击力2300的电子界族怪兽，且自己卡组存在与其属性相同并可加入手卡的「@火灵天星」怪兽
function c6552971.chkfilter(c,tp)
	return c:IsRace(RACE_CYBERSE) and c:GetAttack()==2300 and not c:IsPublic()
		-- 检查自己卡组中是否存在至少1张与该怪兽属性相同、可加入手卡的「@火灵天星」怪兽
		and Duel.IsExistingMatchingCard(c6552971.thfilter,tp,LOCATION_DECK,0,1,nil,c:GetAttribute())
end
-- 过滤函数：筛选卡名带有「@火灵天星」(0x135)、属性与参数一致且可以加入手卡的怪兽
function c6552971.thfilter(c,att)
	return c:IsSetCard(0x135) and c:IsAttribute(att) and c:IsAbleToHand()
end
-- 效果发动条件与操作信息设置：检测手卡·额外卡组是否存在满足条件的怪兽，并宣言卡组检索效果信息
function c6552971.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：确认手卡或额外卡组中存在至少1只符合条件的电子界族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c6552971.chkfilter,tp,LOCATION_HAND+LOCATION_EXTRA,0,1,nil,tp) end
	-- 设置连锁操作信息：声明本效果将从己方卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：选择并向对方展示1只攻击力2300的电子界族怪兽（手卡展示后洗切手卡），注册本回合特召监听与结束阶段2300伤害效果，再从卡组检索同属性「@火灵天星」怪兽，最后施加不能发动电子界族以外怪兽效果的自肃；【注意】本函数注册自肃e3前缺少 if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end 守卫
function c6552971.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 提示玩家选择要给对方确认观看的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让玩家从手卡或额外卡组选择1只满足条件的攻击力2300的电子界族怪兽
	local rc=Duel.SelectMatchingCard(tp,c6552971.chkfilter,tp,LOCATION_HAND+LOCATION_EXTRA,0,1,1,nil,tp):GetFirst()
	if rc then
		local att=rc:GetAttribute()
		-- 向对方展示所选怪兽
		Duel.ConfirmCards(1-tp,rc)
		-- 若展示的怪兽来自手卡，则洗切己方手卡
		if rc:IsLocation(LOCATION_HAND) then Duel.ShuffleHand(tp) end
		-- 发动后，这个回合中自己对这个效果给人观看的怪兽或者那些同名怪兽的特殊召唤没有成功的场合，
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_SPSUMMON_SUCCESS)
		e1:SetLabel(rc:GetCode())
		e1:SetOperation(c6552971.regop)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 在场上注册不入连锁的持续监听效果e1，用于记录本回合是否成功特殊召唤过所展示怪兽或其同名怪兽；【注意/YGO393】静态分析在函数首个注册点报缺少 if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end 守卫，真正必须加守卫的是第64行注册「这张卡的发动后…」自肃效果e3处（被复制效果时不应施加自肃）
		Duel.RegisterEffect(e1,tp)
		-- 结束阶段让自己受到2300伤害。把持有和那只怪兽相同属性的1只「@火灵天星」怪兽从卡组加入手卡。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_END)
		e2:SetCountLimit(1)
		e2:SetReset(RESET_PHASE+PHASE_END)
		e2:SetCondition(c6552971.damcon)
		e2:SetOperation(c6552971.damop)
		e2:SetLabelObject(e1)
		-- 向己方注册结束阶段触发的不入连锁效果e2（若本回合未成功特召展示怪兽或其同名怪兽，则受到2300点效果伤害）
		Duel.RegisterEffect(e2,tp)
		-- 提示玩家选择要从卡组加入手卡的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让玩家从卡组选择1只与展示怪兽属性相同的「@火灵天星」怪兽
		local g=Duel.SelectMatchingCard(tp,c6552971.thfilter,tp,LOCATION_DECK,0,1,1,nil,att)
		if #g>0 then
			-- 将所选的「@火灵天星」怪兽加入手卡
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方确认加入手卡的卡
			Duel.ConfirmCards(1-tp,g)
		end
	end
	-- 这张卡的发动后，直到回合结束时自己不能把电子界族以外的怪兽的效果发动。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_CANNOT_ACTIVATE)
	e3:SetTargetRange(1,0)
	e3:SetValue(c6552971.actlimit)
	e3:SetReset(RESET_PHASE+PHASE_END)
	-- 注册玩家自肃效果e3（直到回合结束时己方不能发动电子界族以外的怪兽效果）；【真缺陷/YGO393】此处缺少 if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end 守卫，当本卡效果被复制（而非发动本卡自身）时也会错误地施加此自肃，正确写法应在注册e3前判断 e:IsHasType(EFFECT_TYPE_ACTIVATE)
	Duel.RegisterEffect(e3,tp)
end
-- 过滤函数：判定怪兽是否由己方特殊召唤且卡名与所展示怪兽相同
function c6552971.regfilter(c,tp,code)
	return c:IsSummonPlayer(tp) and c:IsCode(code)
end
-- 监听效果处理：每次有怪兽特殊召唤成功时，若包含己方特召的所展示怪兽或其同名怪兽，则将标签清零表示已完成条件
function c6552971.regop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 then return end
	if eg:IsExists(c6552971.regfilter,1,nil,tp,e:GetLabel()) then
		e:SetLabel(0)
	end
end
-- 结束阶段伤害效果条件：检查关联监听效果的标签是否仍非0（即本回合未能成功特召对应怪兽）
function c6552971.damcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetLabelObject():GetLabel()~=0
end
-- 结束阶段伤害效果处理：给予己方2300点效果伤害
function c6552971.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 让己方受到2300点效果伤害
	Duel.Damage(tp,2300,REASON_EFFECT)
end
-- 发动限制判定函数：禁止发动怪兽卡且种族不是电子界族的效果
function c6552971.actlimit(e,re,rp)
	local rc=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and not rc:IsRace(RACE_CYBERSE)
end
