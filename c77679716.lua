--超重武者装留ブレイク・アーマー
-- 效果：
-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。自己的手卡·场上的这只怪兽当作守备力下降1000的装备卡使用给那只自己怪兽装备。装备怪兽不会被战斗破坏。
-- ②：自己主要阶段，从自己墓地把包含这张卡的「超重武者装留 破坏铠」全部除外，以守备力比原本守备力低的1只「超重武者」怪兽为对象才能发动。给与对方那只怪兽的守备力和那个原本守备力的相差数值的伤害。
function c77679716.initial_effect(c)
	-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。自己的手卡·场上的这只怪兽当作守备力下降1000的装备卡使用给那只自己怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(77679716,0))  --"装备"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c77679716.eqtg)
	e1:SetOperation(c77679716.eqop)
	c:RegisterEffect(e1)
	-- 装备怪兽不会被战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ②：自己主要阶段，从自己墓地把包含这张卡的「超重武者装留 破坏铠」全部除外，以守备力比原本守备力低的1只「超重武者」怪兽为对象才能发动。给与对方那只怪兽的守备力和那个原本守备力的相差数值的伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(77679716,1))  --"效果伤害"
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCost(c77679716.damcost)
	e3:SetTarget(c77679716.damtg)
	e3:SetOperation(c77679716.damop)
	c:RegisterEffect(e3)
end
-- 装备对象过滤函数：筛选自己场上表侧表示的「超重武者」（0x9a）怪兽
function c77679716.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x9a)
end
-- 效果①的目标检测函数：检查魔陷区有空位且自己场上存在除自身外可作为装备对象的表侧「超重武者」怪兽
function c77679716.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [真实脚本缺陷/YGO304] chkc分支漏掉了排除本卡自身（and chkc~=e:GetHandler()），与同函数Duel.IsExistingTarget和Duel.SelectTarget均排除e:GetHandler()不一致；当暗迁士等转移对象的效果触发校验时，可能误将本卡自身设为装备对象导致自我装备异常，应修正为加上and chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c77679716.filter(chkc) end
	-- 检查自己魔陷区是否有至少1个可用空位放置装备卡
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区是否存在除自身（e:GetHandler()）外至少1只满足filter的可取对象怪兽
		and Duel.IsExistingTarget(c77679716.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向玩家发送提示消息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择1只除自身外的表侧「超重武者」怪兽作为装备对象
	Duel.SelectTarget(tp,c77679716.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 效果①的处理函数：确认自身与对象状态有效后将自身当作装备卡装备给目标怪兽，并附加装备限制与守备力下降1000的效果
function c77679716.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取发动时指定的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 若处理时自己魔陷区无空位、对象控制权变更、变为里侧表示或与本效果失去关联，则将本卡送去墓地并中止装备
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 不满足装备条件时以效果原因将自身送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡作为自己魔陷区的装备卡装备给目标怪兽tc
	Duel.Equip(tp,c,tc)
	-- 设置装备对象限制：仅限「超重武者」怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c77679716.eqlimit)
	c:RegisterEffect(e1)
	-- 给那只自己怪兽装备，当作守备力下降1000的装备卡使用。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e2:SetValue(-1000)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
end
-- 装备对象限制函数：仅允许「超重武者」（0x9a）怪兽作为装备对象
function c77679716.eqlimit(e,c)
	return c:IsSetCard(0x9a)
end
-- 效果②的cost筛选函数：筛选卡名为77679716（超重武者装留 破坏铠）且可作为cost除外的卡
function c77679716.cfilter(c)
	return c:IsCode(77679716) and c:IsAbleToRemoveAsCost()
end
-- 效果②的发动代价函数：检查墓地自身可否作为cost除外，发动时把墓地全部同名卡一并表侧除外
function c77679716.damcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	-- 获取自己墓地中全部满足c77679716.cfilter条件的卡（含本卡）
	local g=Duel.GetMatchingGroup(c77679716.cfilter,tp,LOCATION_GRAVE,0,nil)
	-- 将取得的全部同名卡以表侧表示、REASON_COST原因除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 效果②的目标筛选函数：筛选表侧表示、卡名含「超重武者」且当前守备力低于原本守备力的怪兽
function c77679716.damfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9a) and c:GetDefense()<c:GetBaseDefense()
end
-- 效果②的目标检测与选择函数：检查双方场上存在守备力低于原本守备力的「超重武者」怪兽并设为对象
function c77679716.damtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c77679716.damfilter(chkc) end
	-- 检查双方怪兽区是否存在至少1只满足c77679716.damfilter的可取对象怪兽
	if chk==0 then return Duel.IsExistingTarget(c77679716.damfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向玩家发送提示消息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从双方怪兽区选择1只守备力低于原本守备力的表侧「超重武者」怪兽作为对象
	Duel.SelectTarget(tp,c77679716.damfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记效果信息：将给与对方玩家效果伤害（具体数值于效果处理时计算）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end
-- 效果②的处理函数：若目标怪兽仍表侧且与本效果有关联，则计算其守备力与原本守备力的差值并给予对方等量效果伤害
function c77679716.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的目标怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local val=math.abs(tc:GetDefense()-tc:GetBaseDefense())
		-- 以REASON_EFFECT原因给予对方玩家val点效果伤害
		Duel.Damage(1-tp,val,REASON_EFFECT)
	end
end
