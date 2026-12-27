--デス・デンドル
-- 效果：
-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「血兰」装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用时，装备怪兽每次战斗破坏怪兽时把1只「魔草衍生物」（植物族·地·1星·攻/守800）特殊召唤。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c12965761.initial_effect(c)
	-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「血兰」装备，
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(12965761,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c12965761.eqtg)
	e1:SetOperation(c12965761.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(12965761,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 确认这张卡处于同盟装备状态
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c12965761.sptg)
	e2:SetOperation(c12965761.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用时，装备怪兽每次战斗破坏怪兽时把1只「魔草衍生物」（植物族·地·1星·攻/守800）特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(12965761,2))  --"特殊召唤衍生物"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetCondition(c12965761.tkcon)
	e3:SetTarget(c12965761.tktg)
	e3:SetOperation(c12965761.tkop)
	c:RegisterEffect(e3)
	-- （装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e4:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 确认这张卡处于同盟装备状态
	e4:SetCondition(aux.IsUnionState)
	e4:SetValue(c12965761.repval)
	c:RegisterEffect(e4)
	-- （限定只能装备给「血兰」）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_UNION_LIMIT)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetValue(c12965761.eqlimit)
	c:RegisterEffect(e5)
end
c12965761.old_union=true
-- 代破条件判断：破坏原因包含战斗破坏（REASON_BATTLE）
function c12965761.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 同盟装备限制：只能装备给卡名为「血兰」（46571052）的怪兽
function c12965761.eqlimit(e,c)
	return c:IsCode(46571052)
end
-- 筛选场上表侧表示、卡名为「血兰」且当前未装备同盟怪兽的卡
function c12965761.filter(c)
	return c:IsFaceup() and c:IsCode(46571052) and c:GetUnionCount()==0
end
-- 检查装备效果的发动条件、对象转移校验与选择装备对象
function c12965761.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [YGO304 潜在脚本缺陷] 对象转移校验缺少自身排除（chkc~=e:GetHandler()），与同函数 IsExistingTarget/SelectTarget 排除自身不一致；正常情况下本卡不是「血兰」，但若被改名效果视为「血兰」，暗迁士等转对象效果可能将对象转移至本卡自身
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c12965761.filter(chkc) end
	-- 检查本回合尚未使用过同盟装卸效果且魔法与陷阱区域有空位
	if chk==0 then return e:GetHandler():GetFlagEffect(12965761)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区域是否存在除自身外的符合条件的「血兰」作为对象
		and Duel.IsExistingTarget(c12965761.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示玩家选择要装备的对象怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家选择自己怪兽区域1只除自身外的「血兰」作为对象
	local g=Duel.SelectTarget(tp,c12965761.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置操作信息：将自身装备给对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(12965761,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果处理：将自身作为装备卡装备给对象怪兽并赋予同盟状态
function c12965761.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c12965761.filter(tc) then
		-- 若对象离场或不再满足装备条件，则将这张卡送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 尝试将自身表侧装备给对象怪兽，失败则终止处理
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为这张卡设置同盟装备状态标识
	aux.SetUnionState(c)
end
-- 检查解除装备特殊召唤效果的发动条件并登记操作信息
function c12965761.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合尚未使用过同盟装卸效果且主要怪兽区域有空位
	if chk==0 then return e:GetHandler():GetFlagEffect(12965761)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 向对方提示发动了解除装备特殊召唤的效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置操作信息：特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(12965761,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 解除装备特殊召唤效果处理：将这张卡表侧攻击表示特殊召唤
function c12965761.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡表侧攻击表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 衍生物效果的触发条件：处于同盟状态且战斗破坏怪兽的正是装备怪兽
function c12965761.tkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查这张卡处于同盟装备状态且事件触发怪兽等于装备对象
	return aux.IsUnionState(e) and eg:GetFirst()==e:GetHandler():GetEquipTarget()
end
-- 衍生物效果发动时登记操作信息
function c12965761.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：生成1只衍生物
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 设置操作信息：特殊召唤1只衍生物
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 衍生物效果处理：在自己场上特殊召唤1只「魔草衍生物」
function c12965761.tkop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己主要怪兽区域没有空位则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 检查玩家能否特殊召唤「魔草衍生物」（植物族·地·1星·攻/守800）
	if Duel.IsPlayerCanSpecialSummonMonster(tp,12965762,0,TYPES_TOKEN_MONSTER,800,800,1,RACE_PLANT,ATTRIBUTE_EARTH) then
		-- 在自己这边创建1只「魔草衍生物」（12965762）
		local token=Duel.CreateToken(tp,12965762)
		-- 将「魔草衍生物」表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
	end
end
