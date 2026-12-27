--オイルメン
-- 效果：
-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的机械族怪兽装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用的场合，装备怪兽战斗破坏对方怪兽的场合，从卡组抽1张卡。（1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）
function c31768112.initial_effect(c)
	-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的机械族怪兽装备（本效果为装备分支，old_union旧同盟规则）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(31768112,0))  --"破坏"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c31768112.eqtg)
	e1:SetOperation(c31768112.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤（与装备分支共用同一回合的FlagEffect次数限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(31768112,1))  --"抽卡"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 发动条件：确认这张卡处于同盟装备状态（aux.IsUnionState）
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c31768112.sptg)
	e2:SetOperation(c31768112.spop)
	c:RegisterEffect(e2)
	-- （1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 适用条件：确认这张卡处于同盟装备状态（aux.IsUnionState）
	e3:SetCondition(aux.IsUnionState)
	-- 代替破坏判定过滤器：使用aux.UnionReplaceFilter判定破坏原因是否为战斗或效果（REASON_BATTLE+REASON_EFFECT）
	e3:SetValue(aux.UnionReplaceFilter)
	c:RegisterEffect(e3)
	-- 只在这个效果当作装备卡使用的场合，装备怪兽战斗破坏对方怪兽的场合，从卡组抽1张卡。（脚本存在缺陷：drcon未校验被破坏怪兽的控制者，详见第87行说明）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(31768112,2))
	e4:SetCategory(CATEGORY_DRAW)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_BATTLE_DESTROYING)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(c31768112.drcon)
	e4:SetTarget(c31768112.drtg)
	e4:SetOperation(c31768112.drop)
	c:RegisterEffect(e4)
	-- 设定同盟怪兽的装备限制（EFFECT_UNION_LIMIT），且该限制效果不会被无效（EFFECT_FLAG_CANNOT_DISABLE）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_UNION_LIMIT)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetValue(c31768112.eqlimit)
	c:RegisterEffect(e5)
end
c31768112.old_union=true
-- 装备限制判定函数：仅限机械族怪兽（RACE_MACHINE）才能装备本同盟怪兽
function c31768112.eqlimit(e,c)
	return c:IsRace(RACE_MACHINE)
end
-- 装备目标过滤条件：筛选表侧表示、机械族（RACE_MACHINE）且当前未装备同盟怪兽（GetUnionCount()==0）的怪兽
function c31768112.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE) and c:GetUnionCount()==0
end
-- 装备效果的目标检查与声明：检查本回合未使用同盟切换标记、魔法陷阱区有空位，并从自己场上选择1只除自身外的机械族怪兽为对象
function c31768112.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验chkc时缺少排除自身条件（and chkc~=e:GetHandler()），与同函数chk==0及SelectTarget中排除e:GetHandler()不一致；在暗迁士等转移效果对象的场合可能错误放行将对象转移至本卡自身。建议补全为 chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c31768112.filter(chkc) and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c31768112.filter(chkc) end
	-- 检查这张卡本回合是否未使用过装备/解除标记（FlagEffect==0）且自己魔法陷阱区存在空位
	if chk==0 then return e:GetHandler():GetFlagEffect(31768112)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 并且自己怪兽区存在至少1只除这张卡自身（e:GetHandler()）以外的符合filter条件的机械族怪兽
		and Duel.IsExistingTarget(c31768112.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动玩家tp提示“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让tp从自己怪兽区选择1只除自身外的机械族怪兽作为装备对象
	local g=Duel.SelectTarget(tp,c31768112.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置连锁操作信息：声明执行装备操作（CATEGORY_EQUIP），对象为g
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(31768112,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果处理：若自身仍有效且对象不合法则送去墓地，否则执行装备并赋予同盟状态
function c31768112.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的装备对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c31768112.filter(tc) then
		-- 若对象已失去联系或不再符合条件，则将这张卡以效果原因送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将这张卡作为tp的装备卡装备给tc，若装备失败则中止处理
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为这张卡设置同盟装备状态（aux.SetUnionState）
	aux.SetUnionState(c)
end
-- 解除装备特召效果的目标检查：确认本回合未使用标记、怪兽区有空位且能以表侧攻击表示特殊召唤
function c31768112.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查这张卡本回合是否未使用过装备/解除标记且自己主要怪兽区存在空位
	if chk==0 then return e:GetHandler():GetFlagEffect(31768112)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 设置连锁操作信息：声明特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(31768112,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 解除装备特召效果的处理：若仍与效果有联系，则以表侧攻击表示特殊召唤到自己场上
function c31768112.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡无视召唤条件（true）以表侧攻击表示（POS_FACEUP_ATTACK）特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 抽卡效果的发动条件：检查处于同盟状态且触发战斗破坏事件的怪兽是装备怪兽
function c31768112.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO398】卡文写明装备怪兽战斗破坏“对方怪兽”的场合抽卡，但此条件仅校验GetEquipTarget()==eg:GetFirst()，且eqlimit未限定控制者，也未校验被破坏怪兽是否属于对方（例如ec:GetBattleTarget():IsPreviousControler(1-tp)）或装备怪兽控制者是否为tp。一旦装备给对方怪兽或控制权转移后战斗破坏己方怪兽，都会误触发抽卡；应在drcon中补充被破坏怪兽控制者校验。
	return aux.IsUnionState(e) and e:GetHandler():GetEquipTarget()==eg:GetFirst()
end
-- 抽卡效果的目标设置：始终可发动（必发），指定抽卡玩家为tp且抽卡数量为1
function c31768112.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1
	Duel.SetTargetParam(1)
	-- 设置连锁操作信息：声明tp将抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 抽卡效果处理：读取连锁记录的目标玩家和抽卡数量并执行抽卡
function c31768112.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取得目标玩家p与抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因（REASON_EFFECT）从卡组抽d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
