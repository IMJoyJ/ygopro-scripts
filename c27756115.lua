--超重武者装留マカルガエシ
-- 效果：
-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作装备卡使用给那只自己怪兽装备。
-- ②：用这张卡的效果把这张卡装备的怪兽1回合只有1次不会被效果破坏。
-- ③：守备表示怪兽被战斗破坏送去自己墓地时，把这张卡从手卡送去墓地才能发动。那怪兽攻击表示特殊召唤。
function c27756115.initial_effect(c)
	-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作装备卡使用给那只自己怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(27756115,0))
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c27756115.eqtg)
	e1:SetOperation(c27756115.eqop)
	c:RegisterEffect(e1)
	-- ③：守备表示怪兽被战斗破坏送去自己墓地时，把这张卡从手卡送去墓地才能发动。那怪兽攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(27756115,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetRange(LOCATION_HAND)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCost(c27756115.spcost)
	e2:SetTarget(c27756115.sptg)
	e2:SetOperation(c27756115.spop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选表侧表示且卡名含有「超重武者」(0x9a)的卡
function c27756115.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x9a)
end
-- 效果①的对象判定与选择函数：检查对象转移合法性、发动条件及选择1只满足条件的己方怪兽
function c27756115.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验分支 `if chkc then` 缺少自身排除条件 `and chkc~=e:GetHandler()`，与同函数 `Duel.IsExistingTarget`/`Duel.SelectTarget` 排除本卡自身不一致。实战影响：发动后若连锁了暗迁士等转移对象效果，可能将装备对象转移至本卡自身导致非法自装备。正确写法：在返回值末尾补充 `and chkc~=e:GetHandler()`。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c27756115.filter(chkc) end
	-- 发动条件检查：确认自己魔法与陷阱区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 且检查自己主要怪兽区是否存在至少1只除本卡自身外满足filter条件的「超重武者」怪兽可作为对象
		and Duel.IsExistingTarget(c27756115.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向己方玩家发送选择提示：“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让己方从自己怪兽区选择1只除本卡自身外满足filter条件的怪兽并设为当前连锁对象
	Duel.SelectTarget(tp,c27756115.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 效果①的处理函数：校验本卡与对象状态后，将本卡作为装备卡装备给目标怪兽并赋予装备限制与抗破坏效果
function c27756115.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取当前连锁的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查己方魔陷区是否无空位，或对象控制者已变为对方，或对象变为里侧表示，或对象已与效果失去联系
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 若上述任一条件成立导致无法正常装备，则将本卡送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡作为己方的装备卡装备给目标怪兽
	Duel.Equip(tp,c,tc)
	-- ②的装备前提与①中「当作装备卡使用给那只自己怪兽装备」：限定只能装备给「超重武者」怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c27756115.eqlimit)
	c:RegisterEffect(e1)
	-- ②：用这张卡的效果把这张卡装备的怪兽1回合只有1次不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e2:SetCountLimit(1)
	e2:SetValue(c27756115.valcon)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
end
-- 装备限制判定函数：仅允许装备给卡名含有「超重武者」(0x9a)的怪兽
function c27756115.eqlimit(e,c)
	return c:IsSetCard(0x9a)
end
-- 抗破坏理由判定函数：仅当破坏原因包含效果破坏(REASON_EFFECT)时返回true
function c27756115.valcon(e,re,r,rp)
	return bit.band(r,REASON_EFFECT)~=0
end
-- 效果③的代价函数：检查并把本卡从手卡送去墓地作为发动代价
function c27756115.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将本卡送去墓地以支付发动代价(REASON_COST)
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 过滤函数：筛选因战斗破坏送去自己墓地、破坏前在自己怪兽区且为守备表示、并能以表侧攻击表示特殊召唤的怪兽
function c27756115.cfilter(c,e,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_GRAVE) and c:IsReason(REASON_BATTLE)
		and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_DEFENSE)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
-- 效果③的目标函数：检查怪兽区空位及被战破送墓的卡片组eg中是否存在可特殊召唤的目标怪兽
function c27756115.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and eg:IsExists(c27756115.cfilter,1,nil,e,tp) end
	local g=eg:Filter(c27756115.cfilter,nil,e,tp)
	-- 将所有满足cfilter条件的战破怪兽设为广义连锁对象
	Duel.SetTargetCard(g)
	-- 设置操作信息：预计从墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果③的处理函数：筛选仍与本效果保持联系的对象怪兽并以表侧攻击表示特殊召唤
function c27756115.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁对象中仍与本效果保持联系的卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if g:GetCount()>0 then
		-- 将卡片组g中的怪兽以表侧攻击表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_ATTACK)
	end
end
