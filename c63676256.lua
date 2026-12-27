--バスター・ショットマン
-- 效果：
-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的怪兽装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用的场合，装备怪兽的攻击力·守备力下降500。装备怪兽战斗破坏对方怪兽的场合，场上表侧表示存在的和破坏的怪兽相同种族的怪兽全部破坏。（1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）
function c63676256.initial_effect(c)
	-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的怪兽装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(63676256,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c63676256.eqtg)
	e1:SetOperation(c63676256.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(63676256,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限定在同盟装备状态下才能发动解除装备特殊召唤的效果
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c63676256.sptg)
	e2:SetOperation(c63676256.spop)
	c:RegisterEffect(e2)
	-- （装备怪兽被破坏的场合，作为代替把这张卡破坏。）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限定在同盟装备状态下才适用代破效果
	e3:SetCondition(aux.IsUnionState)
	-- 使用通用同盟代破过滤函数（仅代替战斗或效果破坏）
	e3:SetValue(aux.UnionReplaceFilter)
	c:RegisterEffect(e3)
	-- （1只怪兽可以装备的同盟最多1张。）设置同盟装备限制效果
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_UNION_LIMIT)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	-- 只在这个效果当作装备卡使用的场合，装备怪兽的攻击力下降500。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetCode(EFFECT_UPDATE_ATTACK)
	-- 限定在同盟装备状态下才降低装备怪兽的攻击力
	e5:SetCondition(aux.IsUnionState)
	e5:SetValue(-500)
	c:RegisterEffect(e5)
	local e6=e5:Clone()
	e6:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e6)
	-- 装备怪兽战斗破坏对方怪兽的场合，场上表侧表示存在的和破坏的怪兽相同种族的怪兽全部破坏。
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(63676256,2))  --"破坏"
	e7:SetCategory(CATEGORY_DESTROY)
	e7:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e7:SetRange(LOCATION_SZONE)
	e7:SetCode(EVENT_BATTLE_DESTROYING)
	e7:SetCondition(c63676256.descon)
	e7:SetTarget(c63676256.destg)
	e7:SetOperation(c63676256.desop)
	c:RegisterEffect(e7)
end
c63676256.old_union=true
-- 装备对象过滤函数：表侧表示且尚未装备同盟怪兽
function c63676256.filter(c)
	return c:IsFaceup() and c:GetUnionCount()==0
end
-- 装备效果的目标处理：检验目标并选择自己场上1只符合条件的怪兽作为装备对象，且设置本回合使用标记
function c63676256.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 YGO304】对象转移校验 if chkc then 缺少自身排除条件 chkc~=e:GetHandler()，与下方 Duel.IsExistingTarget / Duel.SelectTarget 排除自身不一致；若遭遇暗迁士等转移对象的效果，可能被非法转给本卡自身。应改为 if chkc then return chkc~=e:GetHandler() and chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c63676256.filter(chkc) end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c63676256.filter(chkc) end
	-- 发动检查时确认本回合尚未使用过同盟装卸效果，且自己魔陷区至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(63676256)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己主要怪兽区是否存在至少1只本卡以外可成为装备对象的表侧怪兽
		and Duel.IsExistingTarget(c63676256.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示玩家自己选择要装备的对象怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家自己从自己场上选择1只本卡以外符合条件的怪兽作为对象
	local g=Duel.SelectTarget(tp,c63676256.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置当前连锁的操作信息：装备给选中的1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(63676256,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果的处理函数：若本卡与对象仍有效，则将本卡作为装备卡装备给对象并设为同盟状态；对象失效则将本卡送墓
function c63676256.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c63676256.filter(tc) then
		-- 若对象失效或不再满足装备条件，则以效果原因将本卡送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡作为装备卡装备给对象怪兽，失败则中止处理
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 将本卡标记为同盟装备状态
	aux.SetUnionState(c)
end
-- 解除装备特殊召唤效果的目标处理：检验空位与特召条件，设置操作信息并记录本回合使用标记
function c63676256.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查时确认本回合尚未使用过同盟装卸效果，且自己主要怪兽区至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(63676256)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) end
	-- 设置当前连锁的操作信息：将本卡自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(63676256,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 解除装备特殊召唤效果的处理函数：若本卡仍与效果有关联，则以表侧攻击表示特殊召唤到自己场上
function c63676256.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡以表侧攻击表示特殊召唤到自己场上（此处忽略召唤条件参数为true）
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 破坏效果的发动条件：检查本卡处于同盟状态且触发战斗破坏事件的怪兽是装备怪兽
function c63676256.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷 YGO398】卡文明确限定「装备怪兽战斗破坏对方怪兽的场合」，但本卡 EFFECT_UNION_LIMIT 设为 SetValue(1) 未限制装备对象归属，且此处仅校验 eg:GetFirst()==e:GetHandler():GetEquipTarget()，未检查被破坏怪兽或装备怪兽的控制者（如 ec:GetBattleTarget():IsPreviousControler(1-tp) 或 ec:IsControler(tp)）；装备怪兽控制权转移后破坏己方怪兽也会误触发本效果。应补充对战斗破坏对象控制者的校验。
	return aux.IsUnionState(e) and eg:GetCount()==1 and eg:GetFirst()==e:GetHandler():GetEquipTarget()
end
-- 破坏过滤函数：场上表侧表示且种族与被战斗破坏怪兽相同的怪兽
function c63676256.dfilter(c,rac)
	return c:IsFaceup() and c:IsRace(rac)
end
-- 破坏效果的目标处理：获取被破坏怪兽的种族并统计场上同种族表侧怪兽数量，设置破坏操作信息
function c63676256.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local tc=eg:GetFirst():GetBattleTarget()
	-- 获取场上所有与被战斗破坏怪兽种族相同的表侧表示怪兽
	local desg=Duel.GetMatchingGroup(c63676256.dfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,tc:GetRace())
	-- 设置当前连锁的操作信息：破坏上述同种族表侧表示怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,desg,desg:GetCount(),0,0)
end
-- 破坏效果的处理函数：重新获取与被战斗破坏怪兽同种族的场上表侧表示怪兽并将其全部破坏
function c63676256.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst():GetBattleTarget()
	-- 获取场上所有与被战斗破坏怪兽种族相同的表侧表示怪兽
	local desg=Duel.GetMatchingGroup(c63676256.dfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,tc:GetRace())
	-- 以效果原因破坏筛选出的同种族表侧表示怪兽
	Duel.Destroy(desg,REASON_EFFECT)
end
