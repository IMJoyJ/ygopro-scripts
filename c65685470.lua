--六武衆の御霊代
-- 效果：
-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的名字带有「六武众」的怪兽装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用的场合，装备怪兽的攻击力·守备力上升500。装备怪兽战斗破坏对方怪兽的场合，自己从卡组抽1张卡。（1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）
function c65685470.initial_effect(c)
	-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的名字带有「六武众」的怪兽装备，
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(65685470,0))  --"变成装备卡"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c65685470.eqtg)
	e1:SetOperation(c65685470.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(65685470,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限定此效果仅在本卡作为同盟怪兽处于装备状态时生效
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c65685470.sptg)
	e2:SetOperation(c65685470.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用的场合，装备怪兽的攻击力上升500。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(500)
	-- 限定此攻击力上升效果仅在本卡处于同盟装备状态时生效
	e3:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e3)
	-- 装备怪兽的守备力上升500。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	e4:SetValue(500)
	-- 限定此守备力上升效果仅在本卡处于同盟装备状态时生效
	e4:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e4)
	-- （装备怪兽被破坏的场合，作为代替把这张卡破坏。）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e5:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限定此代替破坏效果仅在本卡处于同盟装备状态时生效
	e5:SetCondition(aux.IsUnionState)
	-- 设置代替破坏的适用原因过滤（战斗破坏或效果破坏）
	e5:SetValue(aux.UnionReplaceFilter)
	c:RegisterEffect(e5)
	-- 装备怪兽战斗破坏对方怪兽的场合，自己从卡组抽1张卡。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(65685470,2))  --"抽卡"
	e6:SetCategory(CATEGORY_DRAW)
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e6:SetCode(EVENT_BATTLE_DESTROYING)
	e6:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e6:SetRange(LOCATION_SZONE)
	e6:SetCondition(c65685470.drcon)
	e6:SetTarget(c65685470.drtg)
	e6:SetOperation(c65685470.drop)
	c:RegisterEffect(e6)
	-- 设置同盟怪兽的装备对象限制（1只怪兽可以装备的同盟最多1张）
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_SINGLE)
	e7:SetCode(EFFECT_UNION_LIMIT)
	e7:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e7:SetValue(c65685470.eqlimit)
	c:RegisterEffect(e7)
end
c65685470.old_union=true
-- 装备限制函数：当前仅判定目标为「六武众」(0x103d)字段，未限定必须为己方场上怪兽
function c65685470.eqlimit(e,c)
	return c:IsSetCard(0x103d)
end
-- 过滤函数：筛选表侧表示、字段为「六武众」(0x103d)且当前未装备同盟怪兽的怪兽
function c65685470.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x103d) and c:GetUnionCount()==0
end
-- 装备效果对象校验函数：检查同回合未使用过同盟上下车效果、魔陷区有空位且己方场上存在除自身外可装备的「六武众」怪兽
function c65685470.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真缺陷/YGO304】对象转移校验 if chkc then 缺少排除本卡自身（chkc~=e:GetHandler()），与同函数 Duel.IsExistingTarget / Duel.SelectTarget 排除 e:GetHandler() 不一致，遭暗迁士等转对象效果干扰时可能将对象转移至本卡自身
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c65685470.filter(chkc) end
	-- 确认本回合尚未发动过同盟装备/解除效果，且己方魔陷区存在空位
	if chk==0 then return e:GetHandler():GetFlagEffect(65685470)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 确认己方怪兽区域存在至少1只除本卡自身外符合条件的「六武众」怪兽
		and Duel.IsExistingTarget(c65685470.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示玩家选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从己方怪兽区域选择1只除自身外满足条件的「六武众」怪兽作为对象
	local g=Duel.SelectTarget(tp,c65685470.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置连锁操作信息：声明本效果将使本卡装备给选中的目标怪兽
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(65685470,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果处理函数：确认自身与对象状态有效后将本卡装备给目标怪兽并赋予同盟状态；若对象无效则将本卡送去墓地
function c65685470.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁选中的对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c65685470.filter(tc) then
		-- 若目标已不与本效果关联或不再满足条件，则将本卡送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡装备给目标怪兽，若装备失败则中止
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 赋予本卡同盟怪兽的装备状态
	aux.SetUnionState(c)
end
-- 解除装备特殊召唤效果的发动校验函数：确认本回合未使用过同盟效果、己方主要怪兽格有空位且自身可表侧攻击表示特殊召唤
function c65685470.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 确认本回合尚未发动过同盟装备/解除效果，且己方主要怪兽区域存在空位
	if chk==0 then return e:GetHandler():GetFlagEffect(65685470)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 设置连锁操作信息：声明本效果将把本卡自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(65685470,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 解除装备效果处理函数：若本卡仍与本效果相关联，则以表侧攻击表示特殊召唤到己方场上
function c65685470.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡以表侧攻击表示特殊召唤到己方场上
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 抽卡效果触发条件函数：当前仅判断本卡处于同盟状态且装备怪兽是战斗破坏者
function c65685470.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【真缺陷/YGO398】卡文写明「装备怪兽战斗破坏对方怪兽」，但 eqlimit 未严格限制己方怪兽且此处仅比对了 GetEquipTarget()==eg:GetFirst()，未校验被破坏怪兽或装备怪兽的控制者（如 ec:GetBattleTarget():IsPreviousControler(1-tp)）；装备给对方怪兽或控制权转移后破坏己方怪兽时也会错误触发抽卡
	return aux.IsUnionState(e) and e:GetHandler():GetEquipTarget()==eg:GetFirst()
end
-- 抽卡效果对象与信息设置函数：设定抽卡玩家为己方、数量为1并声明抽卡操作信息
function c65685470.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁对象玩家为己方
	Duel.SetTargetPlayer(tp)
	-- 设置连锁对象参数（抽卡数量）为1
	Duel.SetTargetParam(1)
	-- 设置连锁操作信息：声明本效果将让己方从卡组抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 抽卡效果处理函数：读取目标玩家与抽卡数量并执行抽卡
function c65685470.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 读取当前连锁记录的目标玩家和抽卡数量参数
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让目标玩家从卡组抽对应数量的卡
	Duel.Draw(p,d,REASON_EFFECT)
end
