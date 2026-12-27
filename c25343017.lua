--寡黙なるサイコプリースト
-- 效果：
-- 这张卡召唤·反转召唤成功时，变成守备表示。1回合1次，可以把1张手卡送去墓地，选择自己墓地存在的1只念动力族怪兽从游戏中除外。这张卡从场上送去墓地时，选择这张卡的效果除外的1只怪兽特殊召唤。
function c25343017.initial_effect(c)
	-- 这张卡召唤·反转召唤成功时，变成守备表示。（此处注册召唤成功时触发的e1，e2克隆用于反转召唤成功时。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(25343017,0))  --"变成守备表示"
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_SINGLE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c25343017.potg)
	e1:SetOperation(c25343017.poop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 1回合1次，可以把1张手卡送去墓地，选择自己墓地存在的1只念动力族怪兽从游戏中除外。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(25343017,1))  --"除外"
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCost(c25343017.rmcost)
	e3:SetTarget(c25343017.rmtg)
	e3:SetOperation(c25343017.rmop)
	c:RegisterEffect(e3)
	-- 这张卡从场上送去墓地时，选择这张卡的效果除外的1只怪兽特殊召唤。（注：spcon中GetFlagEffect未做~=0比较存在Lua布尔误用缺陷，见id=21。）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(25343017,2))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCondition(c25343017.spcon)
	e4:SetTarget(c25343017.sptg)
	e4:SetOperation(c25343017.spop)
	c:RegisterEffect(e4)
	local ng=Group.CreateGroup()
	ng:KeepAlive()
	e4:SetLabelObject(ng)
	e3:SetLabelObject(e4)
end
-- 变防效果的target函数potg：检查这张卡当前是否为攻击表示并登记改变表示形式的操作信息。
function c25343017.potg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAttackPos() end
	-- 设置本次连锁包含改变这张卡表示形式的操作信息（CATEGORY_POSITION）。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,e:GetHandler(),1,0,0)
end
-- 变防效果的operation函数poop：确认自身表侧攻击表示且仍与效果关联后，将其转为表侧守备表示。
function c25343017.poop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsAttackPos() and c:IsRelateToEffect(e) then
		-- 将这张卡改变为表侧守备表示。
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
	end
end
-- 除外效果的cost函数rmcost：确认手卡有至少1张可作为cost送去墓地的卡，并选1张手卡送去墓地（注：函数名用了DiscardHand但筛选IsAbleToGraveAsCost且未附带REASON_DISCARD）。
function c25343017.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时，确认自己手卡存在至少1张可作为cost送去墓地的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
	-- 以cost原因让玩家从手卡选择1张可送去墓地的卡送去墓地（仅含REASON_COST，不视为丢弃）。
	Duel.DiscardHand(tp,Card.IsAbleToGraveAsCost,1,1,REASON_COST)
end
-- 定义除外效果的过滤函数filter：筛选念动力族且可以被除外的卡。
function c25343017.filter(c)
	return c:IsRace(RACE_PSYCHO) and c:IsAbleToRemove()
end
-- 除外效果的target函数rmtg：检查墓地目标合法性，选自己墓地1只满足filter条件的怪兽作为对象并设置操作信息。
function c25343017.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c25343017.filter(chkc) end
	-- 发动检测时，确认自己墓地存在至少1只满足filter条件的念动力族怪兽。
	if chk==0 then return Duel.IsExistingTarget(c25343017.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送选择要除外的卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1只符合条件的念动力族怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c25343017.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置本次连锁包含将所选墓地怪兽除外的操作信息（CATEGORY_REMOVE）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,tp,LOCATION_GRAVE)
end
-- 除外效果的operation函数rmop：将对象怪兽表侧除外后，若自身仍在场关联，则给除外卡打上标准重置标记、把e4的label设为1、在自身尚未带标记时打上RESET_EVENT+0x1680000标记并清空旧记录组rg，最后把该除外卡加入rg。
function c25343017.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取除外效果在发动时所选取的墓地念动力族怪兽对象。
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	-- 确认对象仍与效果关联且为念动力族并成功表侧除外，同时确认这张卡仍与效果关联。
	if tc:IsRelateToEffect(e) and tc:IsRace(RACE_PSYCHO) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 and c:IsRelateToEffect(e) then
		tc:RegisterFlagEffect(25343017,RESET_EVENT+RESETS_STANDARD,0,0)
		e:GetLabelObject():SetLabel(1)
		if c:GetFlagEffect(25343017)==0 then
			c:RegisterFlagEffect(25343017,RESET_EVENT+0x1680000,0,0)
			e:GetLabelObject():GetLabelObject():Clear()
		end
		e:GetLabelObject():GetLabelObject():AddCard(tc)
	end
end
-- 特召效果的发动条件spcon：读取并清零e4的label，意图检查act==1、此前在场上且自身带25343017标记时返回true，否则清空rg并返回false。【真实缺陷 / LUA108】第84行直接把GetFlagEffect返回值当布尔条件，漏写~=0，见id=21。
function c25343017.spcon(e,tp,eg,ep,ev,re,r,rp)
	local rg=e:GetLabelObject()
	local act=e:GetLabel()
	e:SetLabel(0)
	if act==1 and e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
		-- 【真实缺陷 / LUA108】Card.GetFlagEffect(25343017) 返回整数（ocgcore/libcard.cpp:1976-1983 使用 lua_pushinteger），而 Lua 中数值 0 也是真值！因此本条件永远为真，彻底失去了防止标记失效后误触发的保护作用。典型触发场景：祭司发动除外效果后（e4的label=1且自身注册RESET_EVENT+0x1680000即TOFIELD/TODECK/TOHAND/REMOVE标记），若被返回手卡/洗回卡组/除外（不触发EVENT_TO_GRAVE，label仍残留为1但自身标记已被清除），之后重新出场并从场上送去墓地时，GetFlagEffect返回0仍会误判为true放行并跳过else分支的rg:Clear()。应改为 e:GetHandler():GetFlagEffect(25343017)~=0（或 >0）。
		and e:GetHandler():GetFlagEffect(25343017) then return true
	else rg:Clear() return false end
end
-- 定义特召过滤函数spfilter：筛选仍带有25343017标记（即仍由本卡效果除外状态保持未重置）且可被特殊召唤的怪兽。
function c25343017.spfilter(c,e,tp)
	return c:GetFlagEffect(25343017)~=0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 特召效果的target函数sptg：检查对象组rg中是否存在符合spfilter条件的怪兽，若不存在则清空rg并返回false。
function c25343017.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local rg=e:GetLabelObject()
	if chkc then return rg:IsContains(chkc) and c25343017.spfilter(chkc,e,tp) end
	if chk==0 then
		if rg:IsExists(c25343017.spfilter,1,nil,e,tp) then return true
		else rg:Clear() return false end
	end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg=rg:FilterSelect(tp,c25343017.spfilter,1,1,nil,e,tp)
	-- 将选出的怪兽sg设置为当前连锁的对象卡片。
	Duel.SetTargetCard(sg)
	rg:Clear()
	-- 设置本次连锁包含特殊召唤对象怪兽sg的操作信息（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,sg,1,0,0)
end
-- 特召效果的operation函数spop：获取对象怪兽，若仍与效果关联则在自己场上表侧特殊召唤。
function c25343017.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取特召效果在发动时所选取的除外怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
